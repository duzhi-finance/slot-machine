# 光美 新春開運拉霸

光美新春抽獎活動的網頁 App。

| 網址 | 給誰用 |
|---|---|
| `https://duzhi-finance.github.io/slot-machine/` | 客人抽獎 |
| `https://duzhi-finance.github.io/slot-machine/qr.html` | 來店 QR Code（放 iPad 或列印） |
| `https://duzhi-finance.github.io/slot-machine/staff.html` | 店員核銷（要店員密碼） |

## 兩種模式

- **示範模式**（`config.js` 沒填時）：每支手機各自抽，沒有份數限制，用來看畫面和流程。
- **正式模式**（`config.js` 的 LIFF_ID、SUPABASE_URL、SUPABASE_KEY 都填好時）：
  - 客人用 LINE 登入，系統**自動確認有沒有加光美官方帳號好友**，沒加就抽不了
  - 再留手機號碼；**一個 LINE 帳號、一支手機都只能抽一次**
  - 每個獎可以設**份數上限**，送完就不會再抽到，全部送完顯示「獎品已全部送完」
  - 兌換碼存在資料庫，店員在核銷頁用兌換碼、手機或 LINE 名稱查詢並確認兌換
  - 線上抽和來店掃碼抽分開統計

## 正式模式設定步驟

### 一、LINE（約 15 分鐘）

1. **官方帳號開啟 Messaging API**：LINE Official Account Manager（manager.line.biz）→ 右上「設定」→ 左邊「Messaging API」→「啟用 Messaging API」→ 建立一個服務提供者（Provider），名稱填「光美」
2. 到 <https://developers.line.biz/console/> 用同一個 LINE 帳號登入 → 點剛剛的 Provider「光美」→ **Create a new channel → LINE Login**
   - Region：Taiwan；Channel name：光美新春抽獎；Channel description 隨意；App types 勾 **Web app**；Email 填自己的
3. 建好後在這個 LINE Login channel：
   - **Basic settings**：記下最上面的 **Channel ID**（一串數字）；往下找 **Linked LINE Official Account** → Edit → 選光美官方帳號
   - **LIFF** 分頁 → **Add**：Size **Full**；Endpoint URL `https://duzhi-finance.github.io/slot-machine/`；Scopes 勾 **profile**；Add friend option 選 **On (Aggressive)**；按 Add 後記下 **LIFF ID**
   - 最上面 channel 狀態 **Developing** 改成 **Published**

### 二、資料庫（Supabase，免費）

1. <https://supabase.com> 註冊 → **New project**（Region：Northeast Asia (Tokyo)；Database Password 按 Generate）
2. 打開 `https://duzhi-finance.github.io/slot-machine/setup.html`，填 LINE Channel ID 和店員密碼 → 「複製全部設定」
3. Supabase 左邊 **SQL Editor** → 貼上 → **Run**
4. **Project Settings → API**（或 Data API／API Keys）：記下 **Project URL** 和 **anon / Publishable key**（不要用 service_role / Secret key）

### 三、填設定

`config.js` 填入 LIFF ID、Project URL、key（加好友連結已填好 `@817bglal`）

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
- **來店抽獎**：iPad 打開 `qr.html` 放在櫃檯，或按「列印這張海報」。客人用手機相機或 LINE 掃描，會直接在 LINE 裡打開抽獎頁，跟線上共用同一份名單和獎品數量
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
