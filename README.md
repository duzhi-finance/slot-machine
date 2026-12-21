# 光美 新春開運拉霸

光美新春抽獎活動的網頁 App。

| 網址 | 給誰用 |
|---|---|
| `https://duzhi-finance.github.io/slot-machine/` | 客人抽獎 |
| `https://duzhi-finance.github.io/slot-machine/qr.html` | 來店 QR Code（放 iPad 或列印） |
| `https://duzhi-finance.github.io/slot-machine/staff.html` | 店員核銷（要店員密碼） |

## 用法（店內 iPad 模式，不用設定資料庫）

1. 櫃檯 iPad 打開抽獎頁 `https://duzhi-finance.github.io/slot-machine/`（建議「加入主畫面」）
2. 已經是光美 LINE 好友的客人：出示 LINE 給店員看 → 在 iPad 填姓名、手機 → 勾選 → 抽獎
3. 還沒加的客人：用手機掃 iPad 上（或列印海報 `qr.html`、`docs/line-qr-poster.png`）的 QR Code 加好友
4. 抽完按「換下一位抽獎」
5. 紀錄：同一台 iPad 打開 `staff.html`（頁尾「紀錄」），密碼在 `config.js` 的 `STAFF_PIN`（預設 8888）
   - 可以查詢姓名／手機／兌換碼、確認兌換、下載 Excel（CSV）
   - 紀錄只存在這台 iPad 的瀏覽器裡，**請每天下載一次備份**；不要清除 Safari 的網站資料
6. 一支手機號碼只能抽一次；酒精噴霧 50 份送完就不會再抽到（都是以這台 iPad 的紀錄為準）
7. 改獎項、份數、密碼：編輯 `config.js`

## 進階：雲端資料庫模式（選用）

填好 `config.js` 的 SUPABASE_URL、SUPABASE_KEY 後，改用雲端資料庫：客人可以用自己的手機在家抽，要輸入 LINE 歡迎訊息裡的通關碼。

## 雲端資料庫設定步驟

### 一、資料庫（Supabase，免費）

1. 到 <https://supabase.com> 註冊（用 GitHub 帳號或 Email），按 **New project**
   - Name：`guangmei-lucky`（隨意）
   - Region：**Northeast Asia (Tokyo)**
   - Database Password：按 **Generate a password**（之後用不到，不用記）
2. 打開 `https://duzhi-finance.github.io/slot-machine/setup.html`，設一組**店員密碼**和**開運通關碼**，按「複製全部設定」
3. 回 Supabase，左邊選 **SQL Editor** → 貼上 → 按 **Run**
4. 左邊 **Project Settings → API**（或 **Data API／API Keys**），把這兩個傳給工程師（或自己填進 `config.js`）：
   - **Project URL**（`https://xxxx.supabase.co`）
   - **anon public** key（`eyJ` 開頭），或新版 **Publishable key**（`sb_publishable_` 開頭）。這是公開的
   - ⚠️ 不要給 **service_role** 或 **Secret key**，那是私密金鑰

### 二、填設定

編輯 `config.js`，填入 Supabase Project URL、key，以及官方帳號的**加好友連結**（`https://lin.ee/xxxxxxx`，在 LINE 官方帳號管理後台「加入好友指南」可以找到）

### LINE 官方帳號（manager.line.biz）

- **加入好友的歡迎訊息**：加一句「🧧 開運通關碼：○○○○，到抽獎頁輸入就能抽！」加上抽獎網址
- **自動回應訊息**：關鍵字「抽獎」→ 回覆同樣的通關碼和網址（給本來就是好友的人）

要改店員密碼或通關碼：在 SQL Editor 執行 `update public.settings set staff_pin = '新密碼', pass_code = '新通關碼';`

### 三、設定份數上限

在 Supabase 左邊 **Table Editor → prizes**，直接改：

| 欄位 | 意思 |
|---|---|
| `stock` | 份數上限，空白 = 不限 |
| `weight` | 機率權重（例如 1、4、20、30、45） |
| `given` | 已抽出的份數（系統自動加，不要手動改） |
| `title`、`note` | 獎品名稱、說明（例如 `價值 $1,400・40 分鐘`） |

已經送完的獎，機率會自動分給還有剩的獎。

## 活動進行中

- **暫停／結束活動**：`update public.settings set is_open = false;`（要恢復改回 `true`）
- **店員核銷**：打開 `staff.html`，輸入密碼，輸入客人的兌換碼 → 確認兌換。按錯了可以「取消兌換」
- **來店抽獎**：iPad 打開 `qr.html` 放在櫃檯，或按「列印這張海報」。客人用手機相機掃描；櫃檯 iPad 也可以直接打開抽獎頁讓客人抽，每位抽完按「換下一位抽獎」，跟線上共用同一份名單和獎品數量
- Supabase 免費方案如果**連續 7 天沒人使用**會自動暫停，活動期間正常有人抽就不會；如果暫停了，到 Supabase 按 Restore 即可

## 檔案

| 檔案 | 用途 |
|---|---|
| `index.html` | 抽獎頁 |
| `config.js` | 正式模式的連線設定 |
| `setup.sql` | 資料庫設定（在 Supabase 執行） |
| `staff.html` | 店員核銷頁 |
| `qr.html` | 來店 QR Code 海報 |
| `manifest.webmanifest`、`sw.js`、`icons/` | 加到主畫面、離線用 |
| `vendor/qrcode.js` | 產生 QR Code 的程式庫（MIT 授權） |
| `classic.html` | 另一台一般拉霸機小遊戲（跟活動無關） |

改了網站內容後，把 `sw.js` 第一行的 `VERSION` 數字加一。
