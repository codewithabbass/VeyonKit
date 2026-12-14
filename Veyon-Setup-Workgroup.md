# Veyon Setup Guide — Office WITHOUT a Domain

Use this guide if your office computers are **NOT joined to a Windows domain**.
(If they are joined to a domain, use **`Veyon-Setup-Domain.md`** instead.)

---

## 📖 First, 3 words you need to know

| Word | What it means |
|---|---|
| **Admin PC** | **Your** computer. The one that will **watch** all the screens. There is only **one**. |
| **Employee PC** | The computers that will **be watched**. There can be many (30, 50, ...). |
| **VeyonKit folder** | The folder with all the files. It's on the admin PC at `Downloads\VeyonKit`. |

---

## 🗺️ The whole job in 7 steps

Do the steps **in this order**. Don't skip any.

| Step | Which computer | What you do | Time |
|:---:|---|---|---|
| **1** | 🖥️ Admin PC | Install Veyon | 2 min |
| **2** | 🖥️ Admin PC | Double-click `Setup-AdminPC.bat` | 1 min |
| **3** | 🖥️ Admin PC | Sign out and sign back in | 1 min |
| **4** | 💻 **Every** employee PC | Double-click `Install-Veyon-Client.bat`, write down the computer name | 1 min each |
| **5** | 🖥️ Admin PC | Double-click `Add-Computers.bat`, type the computer names | 2 min |
| **6** | 🖥️ Admin PC | Open **Veyon Master** and see all the screens | 1 min |
| **7** | 🖥️ Admin PC | Double-click `Screenshot-Logger.bat` to save screenshots automatically | 1 min |

**That's all.** After step 7, everything runs by itself, every day.

---

## 💡 Before you start: 3 small tips

1. **"Do you want to allow this app to make changes?"** → always click **Yes**.
2. **Blue box: "Windows protected your PC"** → click **More info** → click **Run anyway**.
3. **See file endings like `.bat` and `.txt`:** open File Explorer → click **View** → **Show** → tick **File name extensions**. This avoids a lot of confusion.

---

## STEP 1 — Install Veyon on the Admin PC

📍 **Where:** 🖥️ Admin PC

1. Open the **VeyonKit** folder.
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
6. Press any key to close the window.

🎁 **What you get:** a new folder **`C:\VeyonMaster`** with everything inside:

```
C:\VeyonMaster\
├── Add-Computers.bat       ← used in Step 5
├── Screenshot-Logger.bat   ← used in Step 7
├── VeyonDeploy\            ← used in Step 4 (copy this to employee PCs)
├── VeyonLogger\            (the screenshot program, don't touch)
└── Screenshots\            (your screenshots will appear here)
```

❌ **If it says ERROR:** read the line above it. Most common:
- *"Veyon is not installed"* → do Step 1 first.
- *"Close Veyon Configurator first"* → close it and run again.

---

## STEP 3 — Sign out and sign back in

📍 **Where:** 🖥️ Admin PC

1. Click **Start** → click your **name/picture** → **Sign out**.
2. Sign back in.

⚠️ **Don't skip this.** Without it, Veyon Master says **"Authentication impossible"**.

---

## STEP 4 — Install on every employee PC

📍 **Where:** 💻 each employee PC, one by one

**A) Copy the folder**
1. On the **admin PC**, open `C:\VeyonMaster`.
2. Copy the whole **`VeyonDeploy`** folder to a **USB stick**.
   (You can also zip it and send it on Slack or by email.)

**B) On each employee PC**
1. Plug in the USB stick and copy the **`VeyonDeploy`** folder to the **Desktop**.
2. Open it and double-click **`Install-Veyon-Client.bat`**.
3. Click **Yes** when Windows asks. If it asks for a password, use an **administrator** account.
4. Wait about 1 minute.

✅ **You should see:**
```
 ==============================================
  DONE - Veyon now starts automatically with Windows.
 ==============================================
  Send these details to your admin:
    Computer name : CCDESIGNDESK002
    IP address    : 192.168.0.192
```
5. ✏️ **Write down the computer name** and who sits there, for example *John = CCDESIGNDESK002*.
6. Press any key to close. You can now delete the folder from the Desktop.

🔁 **Repeat on every employee PC.**

Nobody ever needs to open Veyon on these PCs. It starts by itself with Windows.

❌ **If it says ERROR:**
- *"Missing file"* → copy the **whole** VeyonDeploy folder, not just one file.
- *"looks like the ADMIN PC"* → you're on the wrong computer. This step is for employee PCs only.

---

## STEP 5 — Tell the Admin PC about the employee PCs

📍 **Where:** 🖥️ Admin PC

1. Make sure **Veyon Configurator is closed**.
2. Open `C:\VeyonMaster`.
3. Double-click **`Add-Computers.bat`** and click **Yes**.
4. Press **1** to type them one by one.
5. For each PC, type the person's name, press Enter, then type the computer name you wrote down in Step 4 and press Enter:
   ```
   Employee or PC name (just press Enter to finish): John
   Computer name or IP address: CCDESIGNDESK002
     Reachable.
     + Veyon Master : John = CCDESIGNDESK002
     + Logger list  : John = CCDESIGNDESK002
   ```
6. When all PCs are added, just press **Enter** on an empty name to finish.

✅ **"Reachable"** means the admin PC can find that PC. 👍

⚠️ **"WARNING: no reply"** means that PC is switched off, or the name is wrong. Check the name. If the PC is on and the name is right, use its **IP address** instead (it was shown in Step 4).

---

## STEP 6 — Watch the screens

📍 **Where:** 🖥️ Admin PC

1. Click **Start** → open **Veyon Master**.
2. Click **Locations & computers**, the button at the **bottom-left**.
3. Tick **Office**.
4. Click **Locations & computers** again to close that panel.

✅ **You should see:** a small live picture of every employee's screen, with their name under it.

- **Make the pictures bigger:** move the slider at the **bottom-right**.
- **Watch one screen big:** double-click its picture.
- **One PC only:** **right-click** its picture and choose what you want.

⚠️ **Careful!** The top buttons **Power down, Reboot, Log off and Lock** work on **ALL** the PCs at once, unless you clicked a picture first. To act on one PC only, use **right-click**.

---

## STEP 7 — Turn on automatic screenshots

📍 **Where:** 🖥️ Admin PC

1. Open `C:\VeyonMaster`.
2. Double-click **`Screenshot-Logger.bat`** and click **Yes**.
3. Press **1** to take a test screenshot of all PCs right now.

✅ **You should see** lines ending with **OK**, like:
```
2026-12-14_10-35-00,John,CCDESIGNDESK002,OK,C:\VeyonMaster\Screenshots\...
```
4. Press any key, then press **2** to turn on automatic screenshots.
5. Press **Enter** to use every **5 minutes**, or type another number and press Enter.

✅ **You should see:** `SUCCESS` and **"automatic screenshots are ON"**.

📂 **Where are the screenshots?** In `C:\VeyonMaster\Screenshots\<computer name>\<date>\`.
One picture every 5 minutes, and the file name is the time, like `2026-12-14_10-35-00.jpg`.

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

### ➕ A new employee PC arrives
1. Do **Step 4** on the new PC.
2. Do **Step 5** on the admin PC.

### ➖ Remove a PC
1. Open **Veyon Configurator** → **Locations & computers** → click the PC → red **delete** button → **Apply**.
2. Open `C:\VeyonMaster\VeyonLogger\hosts.txt` in Notepad, delete that PC's line, and save.

### ⏸️ Stop screenshots
`Screenshot-Logger.bat` → press **3**.

### 👤 Let another person use Veyon Master on the admin PC
1. Right-click **Start** → **Terminal (Admin)**.
2. Type `net localgroup VeyonAdmins "PCNAME\username" /add` and press Enter.
3. That person signs out and back in.

### ⚙️ Change a setting for all PCs
1. Change it in **Veyon Configurator** on the admin PC, then close it.
2. Run **`Setup-AdminPC.bat`** again. It keeps everything else.
3. Do **Step 4** again on every employee PC, with the new `VeyonDeploy` folder.

### 🗑️ Remove Veyon from an employee PC
1. Right-click **Start** → **Terminal (Admin)**.
2. Type `& "C:\Program Files\Veyon\uninstall.exe" /S /ClearConfig` and press Enter.

---

# 🆘 Problems and fixes

| What you see | What to do |
|---|---|
| **"Authentication impossible"** in Veyon Master | Sign out and sign back in on the admin PC. Still there? Run `Setup-AdminPC.bat` again, then sign out/in again. |
| A PC's picture shows a **lock or key icon** | That PC has an old key. Do **Step 4** again on it with the latest `VeyonDeploy` folder. |
| A PC's picture is **grey / offline** | Is the PC switched on and awake? Is it on the office network? If yes, run `Add-Computers.bat` again and use its **IP address** instead of its name. |
| Screenshot log says **Offline** for a PC that is on | Same fix as above: use the IP address. |
| Screenshot log says **WebAPI not running** | Run `Setup-AdminPC.bat` again. |
| PCs keep showing **Offline** at lunch | They go to sleep. Change their sleep setting: Settings → System → Power → *Never* while plugged in. |
| A script says **file not found**, but you can see the file | The file is probably named `something.txt.txt`. Turn on file extensions (see the tips at the top) and rename it. |
| Something else | Each employee PC writes a log here: `C:\Windows\Temp\veyon-deploy.log`. Open it in Notepad. |

---

# 🔒 Important rules

1. 🔑 **The secret key never leaves the admin PC.** Never copy anything from `C:\ProgramData\Veyon\keys\private`. Anyone who has it can watch every screen.
   The `VeyonDeploy` folder only has the *public* key, so it's safe to copy.
2. 📁 **Keep the screenshots private.** `C:\VeyonMaster\Screenshots` may contain personal messages. Only you should open it.
3. 📝 **Tell employees in writing** that their work PCs are monitored (live view and screenshots), why, and who can see it. Put it in the company policy.
4. 🔔 Employees see a **small pop-up** when their screen is viewed or captured. This is on purpose, so monitoring is open, not secret.

---

# 🔧 For technical people: what the scripts do

| Script | Runs on | Does |
|---|---|---|
| `Setup-AdminPC.bat` | Admin PC | Creates key pair `admin` (keeps an existing one) • exports public key • local group `VeyonAdmins` + your account + SYSTEM can read the private key • sets key-file authentication, built-in computer list, connection notifications • location **Office** • exports `MyConfig.json` (WebAPI off) • enables WebAPI on the admin PC • blocks TCP 11080 from the network • copies the tools to `C:\VeyonMaster` |
| `Install-Veyon-Client.bat` | Employee PC | Silent install without Master • imports `MyConfig.json` and the public key • firewall allow TCP 11100 • restarts service • refuses to run on the admin PC • safe to re-run |
| `Add-Computers.bat` | Admin PC | Adds each PC to Veyon location **Office** and to `VeyonLogger\hosts.txt` • skips duplicates • option 2 imports `Name;Host` lines from a file |
| `Screenshot-Logger.bat` | Admin PC | Test run / scheduled task "Veyon Screenshot Logger" (SYSTEM, every N minutes) / log / folder |
| `Veyon-ScreenshotLogger.ps1` | Admin PC | For each PC: 2-second TCP 11100 check → Veyon WebAPI (localhost:11080) key auth → JPEG framebuffer (1280 px, quality 60) → CSV log • deletes day folders older than 30 days |

**Ports:** 11100 (Veyon Service on employee PCs) • 11080 (WebAPI, admin PC only, blocked from the network).
**Files you must not move:** `C:\Program Files\Veyon` (the program) and `C:\ProgramData\Veyon` (keys and settings).
**No domain DNS:** if computer names don't resolve reliably, give each PC a fixed IP (a DHCP reservation in the router) and add PCs by IP.
