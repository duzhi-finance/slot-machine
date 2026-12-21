// =====================================================================
//  光美 新春開運拉霸：連線設定（抽獎頁、店員頁、QR Code 頁共用）
//  四個都填好，才會啟用「加 LINE 好友才能抽、一個帳號一次、份數上限」。
//  沒填的話，網站會用「示範模式」（每支手機各自抽，沒有份數限制）。
// =====================================================================
window.GM_CONFIG = {
  LIFF_ID: '',          // LINE Developers → LIFF 的 LIFF ID，例如 '2001234567-AbCdEfGh'
  SUPABASE_URL: '',     // Supabase → Project Settings → API 的 Project URL，例如 'https://xxxx.supabase.co'
  SUPABASE_KEY: '',     // 同一頁的 anon public key（這把是公開的，可以放在網頁裡）
  LINE_OA_URL: ''       // 官方帳號的加好友連結，例如 'https://lin.ee/xxxxxxx'
};
