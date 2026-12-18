# CineVault for iPhone

Shows the movies of your PC CineVault (posters, VJs, series with seasons, My List, resume) and plays them
over your Wi-Fi. Installed with Sideloadly.

## 1. Build the .ipa on GitHub (once)

1. Create a new repository on github.com (private is fine) and upload ALL the files of this zip
   (keep the `.github` folder). Easiest: on the repository page press **Add file > Upload files**
   and drag the contents of the unzipped folder in.
2. Open the **Actions** tab. If asked, press "I understand my workflows, go ahead and enable them".
3. Choose **Build iPhone app** > **Run workflow**. Wait about 5 minutes for the green tick.
4. Open the finished run, scroll to **Artifacts** and download **CineVault-iPhone**. Unzip it: inside is `CineVault.ipa`.

## 2. Install with Sideloadly

1. Plug the iPhone into the computer, open Sideloadly, drag `CineVault.ipa` in.
2. Enter your Apple ID and press Start. On the iPhone: Settings > General > VPN & Device Management > trust your Apple ID.
3. A free Apple ID app expires after 7 days: sign it again with Sideloadly (your data stays).
4. When iOS asks "CineVault would like to find devices on your local network", press Allow.

## 3. On the PC

Copy the files of `CineVault_PC_update` over your CineVault project folder (the one with CineVault.vbproj),
build in Visual Studio, start CineVault, sign in as admin and press **iPhone** (top right). It shows an address
such as `http://192.168.1.20:8750`. Type it into the iPhone app and sign in with your CineVault account.
If it cannot connect, press **Allow in firewall** in that window. PC and iPhone must be on the same Wi-Fi,
and CineVault must be open on the PC.

The iPhone plays MP4, M4V and MOV. MKV/AVI/WMV are listed but cannot play on an iPhone.
