/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "SvalDialog.h"

#include <gtk/gtk.h>
#include <gtk/gtkunixprint.h>
#include <unistd.h>

#include <map>

#include "HeadlessWidget.h"
#include "SvalWindowHost.h"
#include "mozilla/GRefPtr.h"
#include "nsIFilePicker.h"
#include "nsPrintSettingsGTK.h"
#include "nsReadableUtils.h"
#include "nsThreadUtils.h"

namespace mozilla::widget {

// Takes what the dialog answered, or null when the user closed it.
using Answer = std::function<void(GVariant*)>;

static std::map<int32_t, Answer>& Questions() {
  static std::map<int32_t, Answer> questions;
  return questions;
}

static void Ask(uint32_t aDialog, nsIWidget* aParent, GVariantBuilder& aFields,
                Answer&& aDone) {
  MOZ_ASSERT(NS_IsMainThread());
  static int32_t sLast = 0;
  RefPtr<GVariant> fields =
      dont_AddRef(g_variant_ref_sink(g_variant_builder_end(&aFields)));
  nsIWidget* window = aParent ? aParent->GetTopLevelWidget() : nullptr;
  Msg msg = {.type = MSG_DIALOG, .code = aDialog, .count = ++sLast};
  // Every widget of a hosted Sval's main process is a HeadlessWidget.
  msg.view = window ? static_cast<HeadlessWidget*>(window)->SvalView() : 0;
  const int fd = SvalWindowHost::MakeFile(nsDependentCSubstring(
      static_cast<const char*>(g_variant_get_data(fields)),
      g_variant_get_size(fields)));
  Questions()[msg.count] = std::move(aDone);
  if (fd < 0) {
    NS_DispatchToMainThread(NS_NewRunnableFunction(
        "SvalDialog::Ask",
        [id = msg.count] { SvalDialog::OnAnswer(id, EmptyCString()); }));
    return;
  }
  SvalWindowHost::Send(msg, fd);
  close(fd);
}

void SvalDialog::OnAnswer(int32_t aId, const nsCString& aData) {
  auto question = Questions().extract(aId);
  if (question.empty()) {
    return;
  }
  RefPtr<GVariant> fields;
  if (!aData.IsEmpty()) {
    GBytes* bytes = g_bytes_new(aData.get(), aData.Length());
    fields = dont_AddRef(g_variant_ref_sink(
        g_variant_new_from_bytes(G_VARIANT_TYPE_VARDICT, bytes, FALSE)));
    g_bytes_unref(bytes);
  }
  question.mapped()(fields);
}

static void AddText(GVariantBuilder& aFields, const char* aKey,
                    const nsCString& aText) {
  // A GVariant takes valid UTF-8 alone, and a page can name a file.
  g_variant_builder_add(
      &aFields, "{sv}", aKey,
      g_variant_new_string(
          IsUtf8(aText)
              ? aText.get()
              : NS_ConvertUTF16toUTF8(NS_ConvertUTF8toUTF16(aText)).get()));
}

static void AddInt(GVariantBuilder& aFields, const char* aKey, int32_t aValue) {
  g_variant_builder_add(&aFields, "{sv}", aKey, g_variant_new_int32(aValue));
}

void SvalDialog::ChooseFiles(nsIWidget* aParent, const Files& aFiles,
                             FilesChosen&& aDone) {
  GVariantBuilder fields;
  g_variant_builder_init(&fields, G_VARIANT_TYPE_VARDICT);
  AddText(fields, "title", aFiles.mTitle);
  AddText(fields, "accept", aFiles.mAccept);
  AddInt(fields, "save", aFiles.mMode == nsIFilePicker::modeSave);
  AddInt(fields, "folders", aFiles.mMode == nsIFilePicker::modeGetFolder);
  AddInt(fields, "multiple", aFiles.mMode == nsIFilePicker::modeOpenMultiple);
  if (aFiles.mMode == nsIFilePicker::modeSave) {
    AddText(fields, "name", aFiles.mName);
  }
  if (aFiles.mFolder) {
    nsCOMPtr<nsIFile> place;
    aFiles.mFolder->Clone(getter_AddRefs(place));
    const bool selects =
        !aFiles.mName.IsEmpty() && aFiles.mMode != nsIFilePicker::modeSave;
    if (place && selects) {
      place->AppendNative(aFiles.mName);
    }
    nsAutoCString path;
    if (place && NS_SUCCEEDED(place->GetNativePath(path))) {
      g_variant_builder_add(&fields, "{sv}", selects ? "file" : "folder",
                            g_variant_new_bytestring(path.get()));
    }
  }
  GVariantBuilder filters;
  g_variant_builder_init(&filters, G_VARIANT_TYPE("a(ss)"));
  for (size_t i = 0; i < aFiles.mFilters.Length(); i++) {
    const auto& name = aFiles.mFilterNames[i];
    g_variant_builder_add(
        &filters, "(ss)",
        name.IsEmpty() ? aFiles.mFilters[i].get() : name.get(),
        aFiles.mFilters[i].get());
  }
  g_variant_builder_add(&fields, "{sv}", "filters",
                        g_variant_builder_end(&filters));
  AddInt(fields, "filter", aFiles.mFilter);
  Ask(DIALOG_FILES, aParent, fields,
      [done = std::move(aDone), filter = aFiles.mFilter](GVariant* aAnswer) {
        nsTArray<nsCString> addresses;
        int32_t chosen = filter;
        if (aAnswer) {
          GVariantIter* iter = nullptr;
          if (g_variant_lookup(aAnswer, "addresses", "as", &iter)) {
            const gchar* address;
            while (g_variant_iter_next(iter, "&s", &address)) {
              addresses.AppendElement(address);
            }
            g_variant_iter_free(iter);
          }
          g_variant_lookup(aAnswer, "filter", "i", &chosen);
        }
        done(std::move(addresses), chosen);
      });
}

void SvalDialog::ChooseColor(nsIWidget* aParent, const nsAString& aTitle,
                             nscolor aColor, const nsTArray<nscolor>& aPalette,
                             ColorChosen&& aDone) {
  GVariantBuilder fields;
  g_variant_builder_init(&fields, G_VARIANT_TYPE_VARDICT);
  AddText(fields, "title", NS_ConvertUTF16toUTF8(aTitle));
  const auto packed = [](nscolor aFrom) {
    return guint32(NS_GET_R(aFrom) << 16 | NS_GET_G(aFrom) << 8 |
                   NS_GET_B(aFrom));
  };
  g_variant_builder_add(&fields, "{sv}", "color",
                        g_variant_new_uint32(packed(aColor)));
  GVariantBuilder palette;
  g_variant_builder_init(&palette, G_VARIANT_TYPE("au"));
  for (const nscolor color : aPalette) {
    g_variant_builder_add(&palette, "u", packed(color));
  }
  g_variant_builder_add(&fields, "{sv}", "palette",
                        g_variant_builder_end(&palette));
  Ask(DIALOG_COLOR, aParent, fields,
      [done = std::move(aDone)](GVariant* aAnswer) {
        guint32 color;
        if (aAnswer && g_variant_lookup(aAnswer, "color", "u", &color)) {
          done(Some(
              NS_RGB(color >> 16 & 0xff, color >> 8 & 0xff, color & 0xff)));
        } else {
          done(Nothing());
        }
      });
}

void SvalDialog::ChooseApp(nsIWidget* aParent, const nsACString& aTitle,
                           const nsACString& aContentType, AppChosen&& aDone) {
  GVariantBuilder fields;
  g_variant_builder_init(&fields, G_VARIANT_TYPE_VARDICT);
  AddText(fields, "title", PromiseFlatCString(aTitle));
  AddText(fields, "type", PromiseFlatCString(aContentType));
  Ask(DIALOG_APP, aParent, fields,
      [done = std::move(aDone)](GVariant* aAnswer) {
        const gchar* id = nullptr;
        nsCString app;
        if (aAnswer && g_variant_lookup(aAnswer, "app", "&s", &id)) {
          app = id;
        }
        done(app);
      });
}

// GTK 3 here and GTK 4 in sval-window both write these two as a key file.
void SvalDialog::ChoosePrint(nsIWidget* aParent, nsIPrintSettings* aSettings,
                             PrintChosen&& aDone) {
  RefPtr<nsPrintSettingsGTK> settings = nsPrintSettingsGTK::From(aSettings);
  // Pages per sheet are the printer's to lay out once it is chosen here.
  int32_t perSheet = 1;
  settings->GetNumPagesPerSheet(&perSheet);
  gtk_print_settings_set_number_up(settings->GetGtkPrintSettings(), perSheet);

  GKeyFile* file = g_key_file_new();
  gtk_print_settings_to_key_file(settings->GetGtkPrintSettings(), file,
                                 nullptr);
  gtk_page_setup_to_key_file(settings->GetGtkPageSetup(), file, nullptr);
  gchar* text = g_key_file_to_data(file, nullptr, nullptr);
  GVariantBuilder fields;
  g_variant_builder_init(&fields, G_VARIANT_TYPE_VARDICT);
  AddText(fields, "setup", nsDependentCString(text));
  g_free(text);
  g_key_file_free(file);

  Ask(DIALOG_PRINT, aParent, fields,
      [done = std::move(aDone), settings](GVariant* aAnswer) {
        const gchar* text = nullptr;
        if (!aAnswer || !g_variant_lookup(aAnswer, "setup", "&s", &text)) {
          done(false);
          return;
        }
        GKeyFile* file = g_key_file_new();
        GtkPrintSettings* print = nullptr;
        GtkPageSetup* page = nullptr;
        if (g_key_file_load_from_data(file, text, gsize(-1), G_KEY_FILE_NONE,
                                      nullptr)) {
          print = gtk_print_settings_new_from_key_file(file, nullptr, nullptr);
          page = gtk_page_setup_new_from_key_file(file, nullptr, nullptr);
        }
        if (print && page) {
          settings->SetOutputFormat(nsIPrintSettings::kOutputFormatNative);
          // GTK itself writes the file when that is the printer chosen.
          settings->SetOutputDestination(
              nsIPrintSettings::kOutputDestinationPrinter);
          settings->SetNumPagesPerSheet(1);
          settings->SetGtkPrintSettings(print);
          settings->SetGtkPageSetup(page);
        }
        done(print && page);
        g_clear_object(&print);
        g_clear_object(&page);
        g_key_file_free(file);
      });
}

void SvalDialog::Alert(nsIWidget* aParent, const nsAString& aMessage) {
  GVariantBuilder fields;
  g_variant_builder_init(&fields, G_VARIANT_TYPE_VARDICT);
  AddText(fields, "title", NS_ConvertUTF16toUTF8(aMessage));
  Ask(DIALOG_ALERT, aParent, fields, [](GVariant*) {});
}

}  // namespace mozilla::widget
