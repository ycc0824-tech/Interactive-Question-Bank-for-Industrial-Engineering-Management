# 六標準差綠帶雲端帳號與管理後台

## 部署位置
GitHub Pages 路徑：
`https://ycc0824-tech.github.io/Interactive-Question-Bank-for-Industrial-Engineering-Management/sixsigma/`

此模組使用根目錄 `config.js` 的 Supabase URL 與 Publishable／anon key，沿用既有 Supabase 專案。此資料模組與工業工程管理題庫資料隔離。

## 資料隔離
六標準差專用資料表全部使用 `ssgb_` 前綴：
- `ssgb_admins`
- `ssgb_profiles`
- `ssgb_progress`
- `ssgb_study_sessions`
- `ssgb_question_attempts`
- `ssgb_wrong_questions`

原工業工程管理資料表 `study_sessions`、`question_attempts`、`wrong_questions` 不修改、不共用。

## 啟用步驟
1. 在 Supabase SQL Editor 執行 `supabase/sixsigma-greenbelt-schema.sql`。
2. 確認 Supabase Authentication 已啟用 Email/Password。若要使用 Google 登入，另須在 Auth Providers 設定 Google OAuth。
3. 在 Authentication > URL Configuration 加入以下 Redirect URL：
   `https://ycc0824-tech.github.io/Interactive-Question-Bank-for-Industrial-Engineering-Management/sixsigma/`
4. 先以你的電子郵件建立帳號並完成驗證。
5. 在 SQL Editor 查詢自己的 Auth UID：
   ```sql
   select id, email from auth.users where email = '你的登入電子郵件';
   ```
6. 將查到的 UID 設定為唯一管理者：
   ```sql
   insert into public.ssgb_admins(user_id)
   values ('貼上你的 Auth UID')
   on conflict (user_id) do nothing;
   ```
7. 重新登入六標準差雲端平台。出現「唯一系統管理者」標籤後，管理後台即可查詢全部六標準差帳號、雲端進度、作答紀錄及錯題。

## 同步方式與限制
- 使用者登入後，按「立即同步本機進度」將本機題庫的 `ssgb_questionbank_v11` 作答快照、作答題目索引及錯題索引上傳。
- 同一帳號可在不同裝置登入後讀取雲端快照摘要。
- 此版同步為「本機資料上傳雲端」；尚未將雲端快照自動合併回題庫本身的本機作答狀態。跨裝置完整還原功能需再將題庫頁面加入雙向同步程式。
- 題庫頁面需部署在同一 GitHub Pages 網域，才能讓雲端平台頁面讀取同來源的 localStorage。將互動題庫 HTML 放在此資料夾並命名為 `study.html`，平台的「進入 300 題互動題庫」連結才會生效。
- 管理後台以 Supabase RLS 與 `ssgb_admins` 管理者名單限制。一般使用者不能讀取其他帳號資料，也不能自行授予管理權。
- 前端只使用公開 Publishable／anon key；不得放入 service_role key、資料庫密碼或 OAuth client secret。

## 管理者權限
只有透過 Supabase SQL Editor 直接寫入 `ssgb_admins` 的帳號才是管理者。請勿在前端提供管理者註冊或升權按鈕。若要撤銷管理者，從 Supabase SQL Editor 刪除該 UID 即可。
