// =====================================================================
//  光美 新春開運拉霸：設定（抽獎頁、紀錄頁、QR Code 頁共用）
// =====================================================================
window.GM_CONFIG = {
  LINE_OA_URL: 'https://line.me/R/ti/p/@817bglal',   // 官方帳號的加好友連結（LINE ID：@817bglal）

  // ---------- 店內 iPad 模式（紀錄存在 iPad 上）----------
  STAFF_PIN: '8888',    // 紀錄頁（staff.html）的店員密碼
  OPEN: true,           // 改成 false = 活動結束，不能再抽
  EVENT: '2027',        // 換新活動時改一下，紀錄就會重新開始（舊紀錄不會刪掉）

  // 獎項：w = 機率權重；stock = 份數上限（null = 不限）
  PRIZES: [
    {lv:'頭獎', title:'外泌體臉部保養', note:'價值 $3,500・90 分鐘', sym:'光', w:1,  stock:null},
    {lv:'二獎', title:'外泌體養髮',     note:'價值 $3,500・90 分鐘', sym:'美', w:4,  stock:null},
    {lv:'三獎', title:'耳燭',           note:'',                     sym:'福', w:20, stock:null},
    {lv:'四獎', title:'水晶盤浴',       note:'價值 $1,400・40 分鐘', sym:'春', w:30, stock:null},
    {lv:'普獎', title:'光美酒精噴霧',   note:'',                     sym:null, icon:'囍', w:45, stock:50}
  ],

  // ---------- 雲端資料庫（選用）----------
  // 兩個都填好，就改用雲端資料庫（手機在家也能抽、需要通關碼），見 README
  SUPABASE_URL: '',
  SUPABASE_KEY: ''
};
