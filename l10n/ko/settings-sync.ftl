# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sync and devices category: the sync folder, the user's
### devices, adding a device with a code, restoring from a backup key and
### Crosslink Sync. Also what Sval says about syncing outside Settings: the
### offer of Crosslink Sync, a page scrolled to where another device left
### off, and the question asked when Sval's data moved to another device.

## The sync folder's card.
## Variables:
##   $platform (String) - "macosx", "win" or another system's name.

# The button that shows the sync folder in the system's file manager.
settings-sync-reveal =
    { $platform ->
        [macosx] Finder에서 보기
        [win] 파일 탐색기에서 보기
       *[other] 파일 관리자에서 보기
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = 동기화 중지
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = 동기화 폴더 선택
settings-sync-folder-not-changed = { -brand-short-name }이 동기화 폴더를 바꾸지 못했습니다.
settings-sync-folder-not-opened = { -brand-short-name }이 폴더를 열지 못했습니다.
settings-sync-sync-failed = { -brand-short-name }이 동기화하지 못했습니다.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = 이 기기에 새 동기화 키가 생겼습니다. 다른 기기를 하나씩 다시 추가하세요.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = 기기 추가…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name }이 { $service }에 로그인하지 못했습니다.
settings-sync-sign-in-not-saved = { -brand-short-name }이 { $service } 로그인을 저장하지 못해서 동기화 폴더가 바뀌지 않았습니다.
settings-sync-password-not-saved = { -brand-short-name }이 비밀번호를 저장하지 못해서 동기화 폴더가 바뀌지 않았습니다.
settings-sync-connect-nextcloud-title = Nextcloud에 연결
settings-sync-connect-webdav-title = WebDAV 서버에 연결
settings-sync-connecting = { $where }에 연결하는 중…
settings-sync-browser-title-server = { $host }에서 폴더 선택
settings-sync-browser-title-cloud = { $service } 폴더 선택
settings-sync-browser-loading = 로드 중…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = { $service } 저장 공간을 설정하는 중…
settings-sync-browser-empty = 폴더 없음
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = 아직 폴더가 없습니다. { -brand-short-name }은 Google Drive에서 직접 만든 폴더만 볼 수 있습니다.
settings-sync-browser-creating = “{ $name }” 폴더를 만드는 중…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = 백업에서 복원
settings-sync-restore-body = 백업 키를 붙여넣으세요. { -brand-short-name }이 백업 키를 { $folder } 폴더와 대조해 확인합니다.
# The name of the field that takes the backup key.
settings-sync-restore-field = 백업 키
settings-sync-restore-invalid = 백업 키는 문자와 숫자 52자입니다.
settings-sync-restore-confirm = 복원
settings-sync-restore-checking = 백업 키를 확인하는 중…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = 업그레이드 전의 데이터를 복원하시겠습니까?
settings-sync-restore-update-body = { -brand-short-name }이 업데이트 전에 이 기기에 있던 동기화 데이터로 다시 시작합니다. 업데이트 후 이 기기에서 바꾼 내용은 닫은 탭을 포함해 모두 사라집니다. 같은 업데이트를 받은 다른 기기가 이미 동기화한 내용은 남습니다.
settings-sync-restore-update-confirm = 복원하고 다시 시작
settings-sync-restore-update-no-restart-title = { -brand-short-name }이 지금은 다시 시작할 수 없습니다
settings-sync-restore-update-no-restart-body = 업데이트 전의 동기화 데이터는 복원되지 않았습니다.
settings-sync-restore-update-no-restart-ok = 확인

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } 동기화: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = 이 기기에만 저장

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Workspace를 다른 기기와 직접 동기화할 수 있습니다. 같은 네트워크나 Tailscale 같은 사설 네트워크에서는 변경 내용이 몇 초 안에 도착합니다. { -brand-short-name }은 동기화 폴더를 통한 동기화도 계속합니다.
settings-sync-crosslink-switch = Crosslink Sync 켜기
settings-sync-crosslink-switch-description = 기기마다 Crosslink Sync를 켜야 합니다.
settings-sync-places-switch = 읽던 곳에서 이어 보기
settings-sync-places-switch-description = 다른 기기에서 계속 읽던 탭으로 가면 페이지가 읽던 위치로 스크롤됩니다.
settings-sync-devices-heading = 내 기기
settings-sync-devices-description = 이 기기들이 Workspace를 동기화하고 있습니다. 이 기기에 입력한 이름이 다른 기기에 표시됩니다.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = 이 기기의 이름
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = 이 기기
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = 직접 연결됨
settings-sync-devices-none = 아직 이 기기와 동기화하는 다른 기기가 없습니다.
# This device's name where the system reports none.
settings-sync-device-name-unknown = 이 기기

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name }이 새 기기에 입력할 코드를 표시합니다. 두 기기 모두 { $folder } 폴더와 동기화해야 합니다.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = 새 기기에서 설정 › 동기화 및 기기로 이동해 코드 입력…을 선택한 다음 이 코드를 입력하세요.
settings-sync-offer-making = 코드를 만드는 중…
settings-sync-offer-ready = 코드는 한 시간 동안 사용할 수 있습니다.
# The time left, as minutes and seconds.
settings-sync-offer-expires = { $minutes }:{ $seconds } 후 만료
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = 코드가 만료되었습니다. 새 코드를 받으려면 기기 추가…를 다시 선택하세요.
settings-sync-offer-used = 새 기기가 코드를 사용했습니다.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = 복사됨
settings-sync-offer-not-copied = { -brand-short-name }이 코드를 복사하지 못했습니다. 코드가 선택되어 있습니다.
settings-sync-offer-not-withdrawn = { -brand-short-name }이 코드를 취소하지 못했습니다. 코드는 한 시간 안에 만료됩니다.
settings-sync-offer-folder-gone = { -brand-short-name }이 동기화 폴더를 찾을 수 없습니다.
settings-sync-offer-folder-unreachable = { -brand-short-name }이 동기화 폴더에 접근할 수 없습니다.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = 코드 입력
settings-sync-claim-body = 지금 이 위치로 동기화하고 있는 기기에서 설정 › 동기화 및 기기 › 기기 추가로 이동하세요. 두 기기 모두 { $folder } 폴더와 동기화해야 합니다.
# The name of the field that takes the code.
settings-sync-claim-field = 코드
settings-sync-claim-invalid = 코드는 K7Q4-8MTZ-3RJW처럼 문자와 숫자 12자입니다.
settings-sync-claim-confirm = 코드 입력
settings-sync-claim-looking = 코드를 찾는 중…
settings-sync-claim-joining = 참여하는 중…
settings-sync-claim-no-match = 코드가 맞지 않습니다. 코드를 확인하거나 새 코드를 받으세요.
settings-sync-claim-unreadable = { -brand-short-name }이 동기화 폴더를 읽을 수 없습니다.
settings-sync-claim-folder-gone = { -brand-short-name }이 { $folder } 폴더를 찾을 수 없습니다. { $folder } 폴더가 드라이브에 있다면 드라이브를 연결하세요.
settings-sync-claim-folder-unreachable = { -brand-short-name }이 { $folder } 폴더에 접근할 수 없습니다. { $folder } 폴더에 접근할 수 있을 때까지 { -brand-short-name }이 계속 코드를 찾습니다.
settings-sync-claim-waiting = { -brand-short-name }이 아직 { $folder } 폴더에서 코드를 찾지 못했습니다. 코드가 { $folder } 폴더에 도착하는 데 몇 분이 걸릴 수 있습니다.
settings-sync-claim-found-key = { -brand-short-name }이 동기화 폴더에서 동기화 키를 찾았습니다.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Crosslink Sync로 더 빠르게 동기화
settings-sync-direct-offer-body = 같은 네트워크에 있는 다른 기기와 Workspace를 직접 동기화할 수 있어, 변경 내용이 몇 초 안에 도착합니다. 연결은 안전하게 암호화됩니다.
settings-sync-direct-offer-turn-on = 켜기
settings-sync-direct-offer-not-now = 나중에

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] { $device } 기기에서 읽던 위치로 스크롤했습니다
       *[near] { $device } 기기에서 읽던 위치 근처로 스크롤했습니다
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] 다른 기기에서 읽던 위치로 스크롤했습니다
       *[near] 다른 기기에서 읽던 위치 근처로 스크롤했습니다
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = 되돌아가기

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = { -brand-short-name }을 이 기기로 옮기셨나요?
settings-sync-moved-body = { -brand-short-name }이 마지막으로 다른 기기에서 사용되었습니다. { -brand-short-name }을 이 기기로 옮겼다면, 옮기기 전의 기기로서 계속 동기화합니다. 두 기기를 모두 계속 사용할 예정이라면, 이 기기를 새 기기로 동기화합니다.
settings-sync-moved-same-device = 같은 기기
settings-sync-moved-new-device = 새 기기

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Tailscale을 통한 에이전트 접근

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = 동기화
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = 이 기기의 폴더…
settings-sync-choose-smb = SMB 서버의 폴더…
settings-sync-choose-webdav = WebDAV 서버의 폴더…
settings-sync-choose-nextcloud = Nextcloud의 폴더…
settings-sync-choose-dropbox = Dropbox의 폴더…
settings-sync-choose-onedrive = OneDrive의 폴더…
settings-sync-choose-googledrive = Google Drive의 폴더…
settings-sync-folder-label = 동기화 폴더
settings-sync-folder-change = 변경…
settings-sync-backup-missing = 동기화 키의 백업을 아직 저장하지 않았습니다.
settings-sync-backup-save = 백업 저장…
# The title of the dialog that lists the places.
settings-sync-location-title = { -brand-short-name }이 어디로 동기화할까요?
settings-sync-location-cancel = 취소

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = 폴더 선택
settings-sync-browser-new-folder = 새 폴더…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = 폴더 이름
settings-sync-browser-create = 만들기
settings-sync-browser-retry = 다시 시도
# The button that goes to the folder around the one shown.
settings-sync-browser-back = 뒤로
settings-sync-browser-cancel = 취소
settings-sync-browser-use = 이 폴더 사용

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = SMB 서버에 연결
settings-sync-server-host = 서버 주소
settings-sync-server-share = 공유 폴더
settings-sync-server-user = 사용자 이름
settings-sync-server-password = 비밀번호
settings-sync-server-cancel = 취소
settings-sync-server-connect = 연결

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = 동기화 데이터가 새 시스템으로 옮겨졌습니다
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15는 Workspace를 새로운 방식으로 동기화하며, 업데이트할 때 동기화 데이터를 새 시스템으로 옮겼습니다. 이상한 점이 보이면 도움말 › 의견 보내기…를 선택해 알려 주세요. 동기화가 멈췄다면 업데이트 전에 이 기기에 있던 동기화 데이터를 복원할 수 있습니다.
settings-sync-before-update-restore = 업그레이드 전의 데이터 복원…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = 내 기기
settings-sync-offer-open = 기기 추가…
settings-sync-offer-heading = 기기 추가
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = 일회용 코드
settings-sync-offer-copy = 복사
settings-sync-offer-wait = 코드가 새 기기에 도착하는 데 몇 분이 걸릴 수 있습니다. 새 기기가 동기화될 때까지 설정을 열어 두세요.
settings-sync-offer-warning = 코드와 동기화 폴더를 가진 사람은 누구나 Workspace를 읽고 바꿀 수 있습니다.
# The button that makes the code stop working.
settings-sync-offer-withdraw = 코드 취소

## The Sync key card

settings-sync-key-heading = 동기화 키
settings-sync-key-start-over = 새 동기화 키로 처음부터 다시 시작…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = 이 기기에는 키링이 없습니다. { -brand-short-name }은 동기화 키를 { -brand-short-name } 프로필에 보관합니다.
