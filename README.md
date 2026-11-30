# 工業工程管理個人化學習系統

原有互動式歷屆題庫已整合個人帳號、學習儀表板及雲端紀錄功能，保留原網站網址與題庫內容。

## 系統入口
- 工業工程管理題庫：原有首頁。
- 六標準差綠帶雲端帳號與管理後台：`https://ycc0824-tech.github.io/Interactive-Question-Bank-for-Industrial-Engineering-Management/sixsigma/`。\n- 六標準差資料使用同一 Supabase 專案中的獨立 PostgreSQL schema `sixsigma`，與工業工程管理的 `public` schema 分離。

## 已整合功能
- 練習模式：逐題作答後立即顯示正確答案與解析。
- 模擬考試：作答期間不顯示答案，交卷後統一檢討。
- 電子郵件／密碼註冊登入及 Google OAuth（需在 Supabase 啟用 Google Provider）。
- 雲端保存每次測驗成績與逐題作答紀錄。
- 四科答題正確率、歷次成績及錯題複習統計。
- 錯題跨裝置同步；已答對的錯題標記為已掌握。
- PWA 可安裝至手機主畫面；題庫頁面支援 Service Worker 快取。
- 不含教師後台。

## 啟用雲端功能
1. 建立 Supabase 專案。
2. 在 Supabase SQL Editor 執行 `supabase/schema.sql`。
3. 編輯根目錄 `config.js`，填入 Supabase Project URL 與 anon/public key。
4. 在 Supabase Authentication → URL Configuration，將下列網址加入 Site URL / Redirect URLs：
   `https://ycc0824-tech.github.io/Interactive-Question-Bank-for-Industrial-Engineering-Management/`
5. 如需 Google 登入，在 Supabase Authentication → Providers 啟用 Google，並完成 Google OAuth 憑證設定。
6. 重新整理網站，使用電子郵件註冊或登入。

## 安全注意
- 前端只放 Supabase Project URL 與 anon/public key。
- 絕不可將 service_role key、資料庫密碼或 OAuth client secret 放入 GitHub 前端檔案。
- 三張資料表均啟用 RLS，並以 `auth.uid() = user_id` 限制每位使用者只能存取自己的資料。

## 目前狀態
GitHub Pages 網站已整合雲端功能程式碼，但 `config.js` 目前是佔位設定。完成 Supabase 專案及公開金鑰設定後，登入與雲端同步才會啟用；在此之前，原有本機題庫仍可使用。
