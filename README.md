# 光美 新春開運拉霸

光美新春抽獎活動的網頁 App。客人用手機打開網址就能玩，也可以「加到主畫面」，變成像 App 一樣的圖示，全螢幕開啟、沒網路也能玩。

## 檔案

| 檔案 | 用途 |
|---|---|
| `index.html` | 抽獎頁面（活動內容都在裡面的「活動設定」段落） |
| `manifest.webmanifest` | App 名稱、圖示、顏色（加到主畫面用） |
| `sw.js` | 離線快取 |
| `icons/` | App 圖示 |
| `classic.html` | 另一台一般拉霸機小遊戲（跟活動無關） |

## 上線步驟（GitHub Pages，免費）

1. 打開 GitHub 上這個 repo → **Settings** → 左邊 **Pages**
2. **Source** 選 **Deploy from a branch**
3. **Branch** 選 `claude/youthful-newton-g3uy71`，資料夾選 `/ (root)`，按 **Save**
4. 等一兩分鐘，網址會是：`https://duzhi-finance.github.io/slot-machine/`

## 正式上線前要改

- `index.html` 裡 `TEST_MODE` 改成 `false`（拿掉「測試用：重新抽」按鈕）
- 確認獎項、機率（加起來 100）、兌換期限 `TERMS`

## 之後改了內容

改完 `index.html` 後，把 `sw.js` 第一行的 `VERSION` 改一下（例如 `gm-cny-v2`），客人下次打開就會拿到新版本。

## 客人怎麼加到主畫面

- **iPhone（Safari）**：點下方「分享」按鈕 →「加入主畫面」
- **Android（Chrome）**：點右上角「⋮」→「加到主畫面」或「安裝應用程式」

## 限制

抽獎次數記在客人手機的瀏覽器裡，換瀏覽器或清除資料就能再抽；兌換碼也沒有後台可以查。到店兌換時建議登記兌換碼，同一個碼只能用一次。
