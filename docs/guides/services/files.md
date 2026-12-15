# Your files (home folder)

**Address:** `\\nas.trusted.internal\Home` on Windows, or `smb://nas.trusted.internal/Home` on Mac, Linux and phones

**Works:** at home only, on the house Wi-Fi or plugged in at home.

Each of us has a personal folder on the house server, shown as a **network drive** on your computer. The folders are named after us: **scott**, **andrew** and **ash**. Keep anything you care about in yours: documents, projects, things you would hate to lose.

Your folder is yours. Everyone's folder name shows in the list, but you can only open your own.

## Open your folder

=== "Windows"
    1. Open **File Explorer**.
    2. Click the address bar, type `\\nas.trusted.internal\Home` and press Enter.
    3. Sign in when asked, then open the folder with your name.

    To keep it as a drive, right-click **This PC**, choose **Map network drive** and use the same address.

=== "Mac"
    1. In **Finder**, choose **Go**, then **Connect to Server** (or press ⌘K).
    2. Enter `smb://nas.trusted.internal/Home` and click **Connect**.
    3. Sign in when asked, then open the folder with your name.

=== "Linux"
    1. In your file manager, choose **Other Locations**.
    2. Under **Connect to Server**, enter `smb://nas.trusted.internal/Home`.
    3. Sign in when asked, then open the folder with your name.

=== "iPhone / iPad"
    1. Open the **Files** app, tap the **three dots**, then **Connect to Server**.
    2. Enter `smb://nas.trusted.internal/Home` and tap **Connect**.
    3. Sign in when asked, then open the folder with your name.

=== "Android"
    Android's built-in Files app can't connect to network drives. Use a file manager app that supports **network storage (SMB)**, and add the server `nas.trusted.internal` with the share name `Home`.

## Signing in

Use your own name (the same as your folder) and your own server password.

!!! warning "This is a separate account"
    The file server (TrueNAS) has its own username and password. It is **not** the F9 login used on the websites, so a passkey does not work here.

## Set or reset your password

If you don't have a password yet, or you've forgotten it, you can set a new one yourself:

1. Open <https://reset.f9.casa> (at home, or on the VPN) and confirm it is you with your passkey.
2. Either **choose a password** (at least 14 characters, using at least three of lower case, upper case, numbers and symbols, and not a common password or your name), or press **Set Random Password** and save the one it shows. A random password is shown **once**, so put it in your password manager straight away.
3. Use the new password the next time your computer or phone asks.

The same password is also set for your **Jellyfin** and **Seerr** accounts, so they all stay in step.

If the page says it isn't available for your account, ask Scott.
## Backups

Everything in the home folders is **backed up every night to Backblaze**, a cloud storage company, so it survives even if the server is lost.

- **Encrypted before it leaves the house.** The contents of your files are scrambled before they are uploaded, so Backblaze can't read them. The *names* of files and folders are not hidden.
- **Deleted files are kept for 30 days.** The cloud copy follows what is in the folder, but when you delete or change a file, Backblaze keeps the older version for 30 days before removing it for good. If you delete something by accident, tell Scott within that time. The server also keeps weekly snapshots for a few weeks.
- **Photos have their own backup.** See [Photos (Immich)](immich.md#backups).

## Please remember

- Only the house network can reach these folders, so they won't open on mobile data or someone else's Wi-Fi.
- This is a good home for important files. Files kept only on your own computer are not covered by these backups.
