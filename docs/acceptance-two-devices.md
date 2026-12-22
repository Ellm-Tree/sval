# Acceptance: two browsers, one folder, one Workspace

This is the test of Sval's reason to exist: **two browsers pointed at one
folder converge.** A Workspace made in one appears in the other, and a tab
closed in one disappears from the other.

It is done by hand because it checks what only a person can see: that the
other window updates, that the list reads correctly, and that two devices feel
like one browser. `browser_sval_two_devices.js` and `test_sval_sync.js` run
the parts that need nobody watching.

The steps run two profiles on one machine through a local folder, which leaves
the cloud service out. Then do Step 0 to Step 3 again on two real computers
through a cloud folder, where only the waits are longer.

---

## Step 0: give both devices one key

Each profile makes a sync key of its own, and the key is hashed into the name
of every directory it writes (`syncPrefix`). Two browsers with two keys in one
folder never read each other's files. Pairing gives B the key A uses (spec
§6.7): A shows a code, and the code opens a sealed copy of A's key that A left
in the folder.

```sh
cd /path/to/sval

A=$PWD/build/acceptance/profile-a
B=$PWD/build/acceptance/profile-b
FOLDER=$PWD/build/acceptance/folder
mkdir -p "$FOLDER"
```

1. **Start A:** `SVAL_DEV_PROFILE=$A ./scripts/run.sh`. In Welcome to Sval,
   choose **I'm new to Sval** and go through the steps. On the last step,
   select **Set up sync**. In Settings › Sync and devices, select **A folder
   on this computer…** and pick `$FOLDER`. Close the backup dialog.
2. In A, under Devices, select **Add a device…**. Leave the page open: closing
   it takes the code back.
3. **Start B** from a second terminal, with the same variables set:
   `SVAL_DEV_PROFILE=$B ./scripts/run.sh`. In Welcome to Sval, choose
   **I use Sval on another device**, pick `$FOLDER` and type A's code. Upper
   or lower case works, and so does leaving out the dashes.

**Expect:** B's step reads "Your tabs and settings are here.", and B's panel
shows A's Workspace. A's page reads "The new device used the code."

**Expect on disk:** each synced document has a directory under
`$FOLDER/sval/ws/`: the Workspaces, the settings, the Archive and more. A
device writes `<device>.loro` in it, and a small `<device>.json` that tells
older builds to update. Count devices, never files:

```sh
devices() {
  for d in "$FOLDER"/sval/ws/*/; do
    echo "$(ls "$d" | sed 's/\..*//' | sort -u | wc -l) $d"
  done
}
devices
ls "$FOLDER/sval/pair"      # no offer left
```

At least one directory must report **2**. If every directory reports 1, the
key did not travel, and nothing else here will work. The files are encrypted,
so searching them for a Workspace's name proves nothing.

**Three more checks of the code.** Do them before B joins:

- **A wrong code.** Type `ABCD-EFGH-JKMN` in B while A shows its code. B must
  say the code didn't work. With no code showing in A, B must say something
  different: that it is still looking.
- **A badly shaped code.** Type eleven characters. B must refuse it at once.
- **Closing A's page.** The offer under `$FOLDER/sval/pair/` must go with it.
  Select **Add a device…** again for a new code.

---

## Step 1: tabs opened in A appear in B

1. In **A**, open two tabs.
2. Watch **B**, and press nothing.

**Expect:** both tabs appear in B's Workspace by themselves, in A's order. If
they don't, select **Sync now** in B's Settings › Sync and devices, and note
that you had to.

Close one of the tabs in **B**. It must go from A by itself, too.

---

## Step 2: a rename and a close at the same time

Sval syncs within moments, so two edits only happen at the same time if the
folder is away.

1. With both browsers showing the same tabs, take the folder away:

   ```sh
   mv "$FOLDER" "$FOLDER-away"
   ```

2. In **A**, focus a tab's row, press **F2** and rename the tab.
3. In **B**, focus the same tab's row and press **Delete**.
4. In **A**, move a second tab into a group. In **B**, rename that second tab.
5. Bring the folder back, and select **Sync now** in A, then B, then A:

   ```sh
   mv "$FOLDER-away" "$FOLDER"
   ```

**Expect:** the first tab is gone from both browsers, because **a close beats
an edit made at the same time** (Loro sync spec, "What changes in
behaviour"). The second tab has both changes, its new name and its new group.
While the folder was away, both browsers kept working, and their Sync cards
said they couldn't find the folder.

---

## Step 3: a move made while B is closed

1. In **A**, make two groups with **New group**, and drag a tab into the
   first.
2. When B shows the same, quit **B**.
3. In **A**, drag the tab into the second group.
4. Start **B** again.

**Expect:** B shows the tab in the second group soon after it starts, with
nothing pressed. Click the group if it is folded.

---

## Step 4: kill A while it writes

1. In **A**, rename tabs one after another as fast as you can.
2. While you do, run this in a terminal. The pattern matches only the browser
   on A's profile:

   ```sh
   kill -9 "$(pgrep -f -- "/sval --profile $A")"
   ```

**Expect:** B shows a complete tree, up to the last rename that synced. Start
A again: A shows the same tree, and its next renames reach B. A `.tmp` file
may be left in the folder. No device reads it, and A removes its own old ones
on later writes (`sweep_stale_temporaries` in `tools/sval-folder`).

**Then damage a file.** Plant half of one device's file under a device id that
doesn't exist:

```sh
DIR=$(devices | awk '$1 == 2 { print $2; exit }')
FILE=$(ls "$DIR"*.loro | head -1)
head -c "$(($(wc -c < "$FILE") / 2))" "$FILE" \
  > "${DIR}00000000000000000000000000000099.loro"
```

**Expect:** both browsers go on syncing each other's changes, and the Sync
card says nothing about the file. With `browser.sval.loglevel` set to `Debug`,
the Browser Console's "sync pass" lines count it as one that "would not
decrypt". Delete the planted file afterwards.

---

## Step 5: a loose tab and a group side by side

A Workspace's children are one ordered list that mixes tabs and groups, and
nothing sorts by kind.

1. In **A**, focus a group's row and press **Alt+↓** until the group sits
   between two loose tabs.
2. Look at **B**.

**Expect:** both panels show the same list, with the group between the two
tabs and at the same indent.

---

## What only a person can check

- **Does it look right?** Check the row height, the indent, the focus ring,
  and that a loose tab reads as the group's sibling.
- **Does the other window update calmly?** The list must not jump, and the row
  you were looking at must stay in view.
- **Does it feel fast?** Try it with a Workspace of hundreds of tabs too.
- **The panel on the right**, and in a narrow window.
- **The folder picker:** its wording, where focus goes, and what Escape does.

When you are done, quit both browsers and delete `build/acceptance`.
