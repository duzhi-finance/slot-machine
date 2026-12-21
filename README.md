# 光美 新春開運拉霸

光美新春抽獎活動的網頁 App。

| 網址 | 給誰用 |
|---|---|
| `https://duzhi-finance.github.io/slot-machine/` | 客人抽獎 |
| `https://duzhi-finance.github.io/slot-machine/qr.html` | 來店 QR Code（放 iPad 或列印） |
| `https://duzhi-finance.github.io/slot-machine/staff.html` | 店員核銷（要店員密碼） |

## 兩種模式

- **示範模式**（`config.js` 沒填時）：每支手機各自抽，沒有份數限制，用來看畫面和流程。
- **正式模式**（`config.js` 填好 Supabase 兩項時）：
  - 客人要輸入**開運通關碼**才能抽。通關碼寫在光美官方 LINE 的歡迎訊息裡，加好友才拿得到
  - **一支手機號碼只能抽一次**（換手機、換瀏覽器都一樣）
  - 每個獎可以設**份數上限**，送完就不會再抽到，全部送完顯示「獎品已全部送完」
  - 兌換碼存在資料庫，店員在核銷頁用兌換碼、手機或姓名查詢並確認兌換，同一個獎不能領兩次
  - 線上抽和來店掃碼抽分開統計
  - 通關碼可能被好友轉傳給別人；兌換時可以請客人出示 LINE 好友畫面

## 正式模式設定步驟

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
