# 光美 新春開運拉霸

光美新春抽獎活動的網頁 App。

| 網址 | 給誰用 |
|---|---|
| `https://duzhi-finance.github.io/slot-machine/` | 客人抽獎 |
| `https://duzhi-finance.github.io/slot-machine/qr.html` | 來店 QR Code（放 iPad 或列印） |
| `https://duzhi-finance.github.io/slot-machine/staff.html` | 店員核銷（要店員密碼） |

## 兩種模式

- **示範模式**（`config.js` 沒填時）：每支手機各自抽，沒有份數限制，用來看畫面和流程。
- **正式模式**（`config.js` 四個都填好）：
  - 要用 LINE 登入，而且**加入光美官方帳號好友**才能抽
  - **一個 LINE 帳號只能抽一次**（換手機、換瀏覽器都一樣）
  - 每個獎可以設**份數上限**，送完就不會再抽到，全部送完顯示「獎品已全部送完」
  - 兌換碼存在資料庫，店員在核銷頁確認兌換，同一個碼不能用兩次
  - 線上抽和來店掃碼抽分開統計

## 正式模式設定步驟

### 一、資料庫（Supabase，免費）

1. 到 <https://supabase.com> 註冊（用 GitHub 帳號或 Email），按 **New project**
   - Name：`guangmei-lucky`（隨意）
   - Region：**Northeast Asia (Tokyo)**
   - Database Password：自己設一組並記下來
2. 建好後，左邊選 **SQL Editor** → **New query** → 把 `setup.sql` 整份貼上 → 按 **Run**
   （可以打開 `https://duzhi-finance.github.io/slot-machine/setup.html` 按「複製全部設定」）
3. 左邊 **Project Settings → API**，記下：
   - **Project URL**（`https://xxxx.supabase.co`）
   - **anon public** key（`eyJ` 開頭的長字串），或新版的 **Publishable key**（`sb_publishable_` 開頭）。兩種都可以，都是公開的
   - ⚠️ 不要用 **service_role** 或 **Secret key**，那是私密金鑰

### 二、LINE

1. **官方帳號**：在 LINE Official Account Manager → 設定 → **Messaging API** → 啟用，選一個 Provider（例如「光美」）
2. 同一頁或「加入好友指南」取得**加好友連結**（`https://lin.ee/xxxxxxx`）
3. 到 <https://developers.line.biz> 用同一個 LINE 帳號登入，在**同一個 Provider** 底下按 **Create a new channel → LINE Login**
   - App types 勾 **Web app**
4. 在這個 LINE Login channel：
   - **Basic settings** → 記下 **Channel ID**；下方 **Linked LINE Official Account** 選光美官方帳號
   - **LIFF** 分頁 → **Add**：
     - Size：**Full**
     - Endpoint URL：`https://duzhi-finance.github.io/slot-machine/`
     - Scopes：勾 **profile**
     - Add friend option：**On (Aggressive)**（登入時就會跳出加好友）
     - 建好後記下 **LIFF ID**
   - 最上面把 channel 狀態從 **Developing** 改成 **Published**（沒改的話只有測試人員能登入）

### 三、填設定

1. 在 Supabase SQL Editor 執行（換成你的資料）：

   ```sql
   update public.settings set line_channel_id = '你的 Channel ID', staff_pin = '店員密碼';
   ```

   店員密碼請設 6 碼以上，不要告訴客人。
2. 編輯 `config.js`，填入 LIFF ID、Supabase Project URL、anon key、加好友連結

### 四、設定份數上限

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
- **來店抽獎**：iPad 打開 `qr.html` 放在櫃檯，或按「列印這張海報」。客人用自己的 LINE 掃描，跟線上共用同一份名單和獎品數量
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
