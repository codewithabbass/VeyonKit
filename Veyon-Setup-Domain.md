# Veyon Setup Guide — Office WITH a Domain

Use this guide if your office computers are **joined to a Windows domain**: everyone logs in with a company account, and there is a Windows Server running Active Directory.
(If they are **not** in a domain, use **`Veyon-Setup-Workgroup.md`** instead.)

With a domain, **the server installs Veyon on every PC by itself.** You don't need to visit each PC.

---

## 📖 First, 4 words you need to know

| Word | What it means |
|---|---|
| **Admin PC** | **Your** computer. The one that will **watch** all the screens. There is only **one**. |
| **Server** | The Windows Server that runs the domain (Active Directory). |
| **Employee PC** | The computers that will **be watched**. |
| **Test PC** | **One** employee PC you try first, before doing all of them. |

---

## 🗺️ The whole job in 10 steps

Do the steps **in this order**. Don't skip any.

| Step | Which computer | What you do | Time |
|:---:|---|---|---|
| **1** | 🖥️ Admin PC | Install Veyon | 2 min |
| **2** | 🖥️ Admin PC | Double-click `Setup-AdminPC.bat` | 1 min |
| **3** | 🖥️ Admin PC | Sign out and sign back in | 1 min |
| **4** | 🖥️ ➜ 🗄️ | Copy the `VeyonDeploy` folder from the admin PC to the server | 2 min |
| **5** | 🗄️ Server | Double-click `Setup-Domain.bat`, type **one** test PC name | 2 min |
| **6** | 💻 Test PC | Restart it **two times**, then check it worked | 5 min |
| **7** | 🗄️ ➜ 🖥️ | Make the PC list on the server, then add it on the admin PC | 3 min |
| **8** | 🖥️ Admin PC | Open **Veyon Master** and see the test PC's screen | 1 min |
| **9** | 🗄️ Server | Run `Setup-Domain.bat` again, type **ALL**, restart all PCs | 5 min |
| **10** | 🖥️ Admin PC | Add all PCs (repeat Step 7) and turn on automatic screenshots | 3 min |

**That's all.** After step 10, everything runs by itself, every day. New PCs install Veyon automatically.

---

## 💡 Before you start: 3 small tips

1. **"Do you want to allow this app to make changes?"** → always click **Yes**.
2. **Blue box: "Windows protected your PC"** → click **More info** → click **Run anyway**.
3. **See file endings like `.bat` and `.txt`:** open File Explorer → click **View** → **Show** → tick **File name extensions**.

You need a **Domain Admin** account for the server steps (5, 7 and 9).

---

## STEP 1 — Install Veyon on the Admin PC

📍 **Where:** 🖥️ Admin PC

1. Open the **VeyonKit** folder (in `Downloads`).
2. Double-click **`veyon-setup.exe`**.
3. Click **Yes** when Windows asks.
4. Click **Next**, **Next**, **Install**. Keep everything ticked, especially **Veyon Master**.
5. Click **Finish**.

✅ **You should see:** "Veyon Master" and "Veyon Configurator" in the Start menu.

---

## STEP 2 — Run the Admin PC setup

📍 **Where:** 🖥️ Admin PC

1. Make sure **Veyon Configurator is closed**.
2. Open the **VeyonKit** folder.
3. Double-click **`Setup-AdminPC.bat`**.
4. Click **Yes** when Windows asks.
5. Wait. A black window shows steps `[1/9]` to `[9/9]`.

✅ **You should see:**
```
 ==============================================
  DONE
 ==============================================
```
6. Press any key to close.

🎁 **What you get:** a new folder **`C:\VeyonMaster`**:

```
C:\VeyonMaster\
├── Add-Computers.bat       ← used in Step 7
├── Screenshot-Logger.bat   ← used in Step 10
├── VeyonDeploy\            ← used in Step 4 (goes to the server)
├── VeyonLogger\            (the screenshot program, don't touch)
└── Screenshots\            (your screenshots will appear here)
```

❌ **If it says ERROR:**
- *"Veyon is not installed"* → do Step 1 first.
- *"Close Veyon Configurator first"* → close it and run again.

---

## STEP 3 — Sign out and sign back in

📍 **Where:** 🖥️ Admin PC

1. Click **Start** → click your **name/picture** → **Sign out**.
2. Sign back in.

⚠️ **Don't skip this.** Without it, Veyon Master says **"Authentication impossible"**.

---

## STEP 4 — Copy the VeyonDeploy folder to the server

📍 **Where:** from 🖥️ the admin PC to 🗄️ the server

1. On the **admin PC**, open `C:\VeyonMaster`.
2. Copy the whole **`VeyonDeploy`** folder, using a **USB stick** or the network.
3. On the **server**, paste it straight into the **C: drive**, so the path is exactly:
   ```
   C:\VeyonDeploy
   ```

✅ **You should see** these files in `C:\VeyonDeploy` on the server:
```
admin_public_key.pem
Export-ComputerList.bat
Install-Veyon-Client.bat
MyConfig.json
Setup-Domain.bat
Setup-Domain.ps1
veyon-gpo-install.bat
veyon-setup.exe
```

⚠️ Don't put it on the Desktop or in Downloads. It must be **`C:\VeyonDeploy`**.

💡 **Is your admin PC also the server?** Then skip this step, and in Step 5 use `C:\VeyonMaster\VeyonDeploy` instead.

---

## STEP 5 — Run the server setup (with ONE test PC)

📍 **Where:** 🗄️ Server

1. First pick a **test PC**: one employee PC that is switched on. Find its name on that PC under **Start** → **Settings** → **System** → **About** → **Device name**. For example: `CCDESIGNDESK003`.
2. On the server, open `C:\VeyonDeploy`.
3. Double-click **`Setup-Domain.bat`** and click **Yes**.
4. It works through 5 parts (Share, OU, GPO, Link, Computers). Then it asks:
   ```
   Type ONE computer name to move it here for a test (recommended first),
   type ALL to move every workstation from '...',
   or just press Enter to skip:
   ```
5. Type the **test PC name**, for example `CCDESIGNDESK003`, and press **Enter**.

✅ **You should see:**
```
   Startup script: \\SERVER\Veyon$\veyon-gpo-install.bat
   ...
   Moved CCDESIGNDESK003
==============================================
 DONE. 1 computer(s) in 'Company PCs'.
==============================================
```

🎁 **What it made for you:**
- a shared folder `\\SERVER\Veyon$` that all PCs can read
- a group called **Company PCs** in Active Directory
- a rule (GPO) called **Veyon Deploy** that says *"every PC in Company PCs: install Veyon when you start"*

❌ **If you see yellow text "Could not confirm the startup script"**, add it by hand:
1. Start → **Group Policy Management**.
2. Find **Company PCs** → right-click **Veyon Deploy** → **Edit**.
3. **Computer Configuration** → **Policies** → **Windows Settings** → **Scripts (Startup/Shutdown)** → double-click **Startup**.
4. Click **Add**, type `\\SERVER\Veyon$\veyon-gpo-install.bat` (replace SERVER with your server's name), then **OK**, **OK**.

---

## STEP 6 — Restart the test PC and check

📍 **Where:** 💻 Test PC

1. **Restart** the test PC.
2. When it's back, **restart it again**. (The first restart gets the rule; the second one installs Veyon.)
3. Log in, press **Windows key + R**, type this and press **Enter**:
   ```
   notepad C:\Windows\Temp\veyon-deploy.log
   ```

✅ **You should see** something like:
```
14/12/2026 10:02:11 [CCDESIGNDESK003] Deploying from \\SERVER\Veyon$\
Installer exit code: 0
14/12/2026 10:02:45 [CCDESIGNDESK003] Done
```
**`Done`** at the end means it worked. 🎉

❌ **Notepad says the file doesn't exist?** The rule didn't run yet:
1. Right-click **Start** → **Terminal (Admin)**.
2. Type `gpupdate /force` and press Enter.
3. Restart **two** more times and check again.

❌ **The log says "Share not reachable"?** Run `Setup-Domain.bat` on the server again. It fixes the permissions.

❌ **Laptop on Wi-Fi?** Wi-Fi often connects only *after* login, so the PC can't reach the server during startup. Plug in a network cable for one restart.

---

## STEP 7 — Tell the Admin PC about the PCs

📍 **Where:** 🗄️ Server first, then 🖥️ Admin PC

**A) On the server: make the list**
1. Open `C:\VeyonDeploy`.
2. Double-click **`Export-ComputerList.bat`**.

✅ **You should see:** `Exported 1 computers to C:\VeyonDeploy\computers.txt`

3. *(Optional)* Open `computers.txt` in Notepad and change the first word of each line to the person's name:
   ```
   John;CCDESIGNDESK003.company.local
   ```
   Keep the part after the `;` exactly as it is. Save.

**B) Move the list to the admin PC**

4. Copy **`computers.txt`** to the admin PC, into **`C:\VeyonMaster\`**.

**C) On the admin PC: add them**

5. Make sure **Veyon Configurator is closed**.
6. Open `C:\VeyonMaster` and double-click **`Add-Computers.bat`**, then **Yes**.
7. Press **2** (import a list), then press **Enter**.

✅ **You should see:**
```
  + Veyon Master : John = CCDESIGNDESK003.company.local
  + Logger list  : John = CCDESIGNDESK003.company.local
```

---

## STEP 8 — See the test PC's screen

📍 **Where:** 🖥️ Admin PC

1. Click **Start** → open **Veyon Master**.
2. Click **Locations & computers**, the button at the **bottom-left**.
3. Tick **Office**.
4. Click **Locations & computers** again to close the panel.

✅ **You should see:** a live picture of the test PC's screen. 🎉 **The setup works!**

❌ **Picture shows a lock/key icon or stays grey?** See *Problems and fixes* at the end.

---

## STEP 9 — Do ALL the PCs

📍 **Where:** 🗄️ Server, then all 💻 employee PCs

1. On the server, double-click **`C:\VeyonDeploy\Setup-Domain.bat`** again, then **Yes**.
2. When it asks, type **`ALL`** and press **Enter**.

✅ **You should see:** `Moved ...` for every PC, then `DONE. 30 computer(s) in 'Company PCs'.`

3. Now every PC installs Veyon by itself the next time it **restarts twice**. Either:
   - ask everyone to **restart their PC twice** today, or
   - just wait: they install over the next day or two as people restart normally.

💡 **New PCs in the future:** in **Active Directory Users and Computers**, drag the new PC into **Company PCs**. It installs Veyon by itself.

---

## STEP 10 — Add all PCs and turn on automatic screenshots

📍 **Where:** 🗄️ Server, then 🖥️ Admin PC

**A) Add all PCs to the admin PC**
1. Do **Step 7** again (Export → copy `computers.txt` → `Add-Computers.bat` → **2**).
   PCs already added are skipped automatically.

**B) Turn on screenshots**

2. On the admin PC, open `C:\VeyonMaster` and double-click **`Screenshot-Logger.bat`**, then **Yes**.
3. Press **1** to take a test screenshot of all PCs now.

✅ **You should see** lines ending with **OK**:
```
2026-12-14_10-35-00,John,CCDESIGNDESK003.company.local,OK,C:\VeyonMaster\Screenshots\...
```
4. Press any key, then press **2** to turn on automatic screenshots.
5. Press **Enter** to use every **5 minutes**.

✅ **You should see:** `SUCCESS` and **"automatic screenshots are ON"**.

📂 **Screenshots:** `C:\VeyonMaster\Screenshots\<computer name>\<date>\`. The file name is the time, like `2026-12-14_10-35-00.jpg`.

📋 **Who was on, and when?** Open `C:\VeyonMaster\Screenshots\activity-log.csv` in Excel:

| Status | Means |
|---|---|
| **OK** | PC was on, screenshot saved ✅ |
| **Offline** | PC was off or asleep 💤 |
| **Error: ...** | PC was on, but something went wrong ❌ |

⚠️ **Keep the admin PC switched on** during work hours. It's the one taking the screenshots.

🎉 **You're done!**

---

# 📅 Later: everyday things

### 👀 Watching screens
- **Make the pictures bigger:** slider at the **bottom-right** of Veyon Master.
- **Watch one screen big:** double-click its picture.
- **One PC only:** **right-click** its picture.
- ⚠️ The top buttons **Power down, Reboot, Log off and Lock** work on **ALL** PCs at once unless you clicked a picture first.

### ➕ A new employee PC arrives
1. Join it to the domain as usual.
2. Drag it into **Company PCs** in Active Directory Users and Computers.
3. Restart it twice.
4. Do **Step 7** again.

### ➖ Remove a PC
1. **Veyon Configurator** → **Locations & computers** → click the PC → red **delete** button → **Apply**.
2. Open `C:\VeyonMaster\VeyonLogger\hosts.txt` in Notepad, delete its line, and save.

### ⏸️ Stop screenshots
`Screenshot-Logger.bat` → press **3**.

### ⚙️ Change a setting for all PCs
1. Change it in **Veyon Configurator** on the admin PC, then close it.
2. Run **`Setup-AdminPC.bat`** again. It keeps everything else.
3. Copy the new **`MyConfig.json`** and **`admin_public_key.pem`** from `C:\VeyonMaster\VeyonDeploy` to `C:\VeyonDeploy` on the server, and replace the old ones.
4. Every PC picks up the change **by itself** on its next restart. ✨

### 👤 Let another person use Veyon Master on the admin PC
1. Right-click **Start** → **Terminal (Admin)**.
2. Type `net localgroup VeyonAdmins "DOMAIN\username" /add` and press Enter.
3. That person signs out and back in.

### 🗑️ Remove Veyon from one PC
1. In Active Directory, move the PC **out** of **Company PCs**. Otherwise it reinstalls.
2. On that PC: right-click **Start** → **Terminal (Admin)** → type `& "C:\Program Files\Veyon\uninstall.exe" /S /ClearConfig` and press Enter.

---

# 🆘 Problems and fixes

| What you see | What to do |
|---|---|
| **"Authentication impossible"** in Veyon Master | Sign out and sign back in on the admin PC. Still there? Run `Setup-AdminPC.bat` again, then sign out/in again. |
| No `veyon-deploy.log` file on a PC | The PC didn't get the rule. Is it in **Company PCs**? Run `gpupdate /force` on it and restart twice. |
| Log says **"Share not reachable"** | Run `Setup-Domain.bat` on the server again. |
| Wi-Fi laptop never installs | Plug in a network cable for one restart. Or open `\\SERVER\Veyon$` on it and double-click `Install-Veyon-Client.bat`. |
| A PC's picture shows a **lock or key icon** | That PC has an old key. Check that `C:\VeyonDeploy` on the server has the newest `admin_public_key.pem`, then restart that PC. |
| A PC's picture is **grey / offline** | Is the PC on and awake? On the admin PC, try `ping` and the PC name in Terminal. No reply = the PC is off or not on the network. |
| Screenshot log says **WebAPI not running** | Run `Setup-AdminPC.bat` again. |
| PCs show **Offline** at lunch | They go to sleep. Change the sleep setting on those PCs. |
| The same PC appears **twice** in Veyon Master | It was added once with its short name and once with its full name. Delete one in Veyon Configurator → Locations & computers. |
| A script says **file not found**, but you can see the file | The file is probably named `something.txt.txt`. Turn on file extensions (tips at the top) and rename it. |

---

# 🔒 Important rules

1. 🔑 **The secret key never leaves the admin PC.** Never copy anything from `C:\ProgramData\Veyon\keys\private`. Anyone who has it can watch every screen.
   The `VeyonDeploy` folder only has the *public* key, so it's safe on the server.
2. 📁 **Keep the screenshots private.** `C:\VeyonMaster\Screenshots` may contain personal messages. Only you should open it.
3. 📝 **Tell employees in writing** that their work PCs are monitored (live view and screenshots), why, and who can see it. Put it in the company policy.
4. 🔔 Employees see a **small pop-up** when their screen is viewed or captured. This is on purpose, so monitoring is open, not secret.

---

# 🔧 For technical people: what the scripts do

| Script | Runs on | Does |
|---|---|---|
| `Setup-AdminPC.bat` | Admin PC | Creates key pair `admin` (keeps an existing one) • exports public key • local group `VeyonAdmins` + your account + SYSTEM can read the private key • key-file authentication, built-in computer list, connection notifications • location **Office** • exports `MyConfig.json` (WebAPI off) • enables WebAPI on the admin PC • blocks TCP 11080 from the network • copies the tools to `C:\VeyonMaster` |
| `Setup-Domain.bat` / `.ps1` | Server | Shares its folder as `\\SERVER\Veyon$` (Domain Computers: read, share + NTFS) • OU **Company PCs** • GPO **Veyon Deploy**: computer startup script `veyon-gpo-install.bat` + *Always wait for the network at computer startup and logon* = Enabled (written to SYSVOL `scripts.ini`, Scripts CSE registered, version bumped, verified with `Get-GPOReport`) • links it to the OU • optionally moves one or ALL workstations from the default Computers container |
| `veyon-gpo-install.bat` | Every PC at startup (SYSTEM) | Skips the admin PC • installs silently without Master if missing • imports `MyConfig.json` and the public key • restarts the service • caches both files in `C:\ProgramData\VeyonDeployCache` and re-applies when the share copy changes • logs to `C:\Windows\Temp\veyon-deploy.log` |
| `Export-ComputerList.bat` | Server | Writes `Name;DNSHostName` for every computer in **Company PCs** to `computers.txt` |
| `Add-Computers.bat` | Admin PC | Adds PCs to Veyon location **Office** and to `VeyonLogger\hosts.txt` • skips duplicates • option 2 imports a `Name;Host` list |
| `Screenshot-Logger.bat` + `.ps1` | Admin PC | Scheduled task "Veyon Screenshot Logger" (SYSTEM, every N minutes) • per PC: 2-second TCP 11100 check → Veyon WebAPI key auth → JPEG (1280 px, quality 60) → CSV log • keeps 30 days |
| `Install-Veyon-Client.bat` | Any single PC | Manual fallback, the same install a PC gets at startup |

**Ports:** 11100 (Veyon Service on employee PCs) • 11080 (WebAPI, admin PC only, blocked from the network).
**Files you must not move:** `C:\Program Files\Veyon` (the program) and `C:\ProgramData\Veyon` (keys and settings).
