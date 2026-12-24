# Getting a new phone

Do these in order, and **keep your old phone until the end**. It's the easiest way to set up 1Password on the new one.

!!! warning "Don't wipe the old phone yet"
    Your F9 login uses a passkey kept in **1Password**. If you wipe the old phone before 1Password works on the new one, you could lock yourself out.

## Before you wipe the old phone

### 1. Get 1Password working on the new phone

1. Install **1Password** on the new phone.
2. Sign in. The easiest way is to use 1Password on your old phone to set up another device. Without it, you need your account password **and** your Secret Key.
3. In the new phone's settings, search for **passkeys** or **autofill** and switch 1Password on.
4. Check it: open <https://id.f9.casa> and sign in using only the new phone. 1Password should offer your passkey.

You don't need to make a new passkey. Yours comes across with 1Password.

Stuck? Ask Scott.

### 2. Make sure your photos are safe

On the **old** phone, open Immich and check that the backup has finished and nothing is still waiting. See [Photos](../services/immich.md).

### 3. Move everything else

Move your bank apps, authenticator codes and chats too. They aren't part of the F9 login, and each has its own way of moving.

## Set up the new phone

- **Home Assistant:** install the app and sign in. See [Smart home](../services/home-assistant.md#on-your-phone).
- **Tell Scott you've changed phone.** Alerts, and the dashboard opening on the room you're in, need setting up again for the new one.
- **Immich:** install it, sign in and turn on **Backup**. See [Photos](../services/immich.md#set-up-on-your-phone).
- **Emergency Control:** ask Scott to put it on your phone. See [If the smart home is down](../services/emergency-control.md).
- **Silo:** install it and sign in with a code. See [Movies & TV](../services/silo.md).
- **Printing**, if you use it. See [Printing](../services/printing.md).
- **Shortcuts:** add <https://f9.casa> to your home screen. See [Your account](your-account.md#add-a-shortcut-to-your-phone).

## Last of all

Once everything above works, wipe the old phone. Then remove it from the list of devices in your 1Password account.

Don't delete your passkey: the new phone uses the same one.

## Lost or stolen phone?

Tell Scott straight away so its access can be removed. Then sign in to 1Password on another device, and your passkey will be there. If you can't get into 1Password, ask Scott for a one-time link to set up a new passkey.
