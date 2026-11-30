# 六標準差綠帶雲端帳號與管理後台

## 部署位置
GitHub Pages：
`https://ycc0824-tech.github.io/Interactive-Question-Bank-for-Industrial-Engineering-Management/sixsigma/`

此模組沿用根目錄 `config.js` 的 Supabase URL 與 Publishable／anon key，與工業工程管理題庫共用同一 Supabase 專案及 Auth 登入。

## 資料庫隔離方式
Supabase 一個專案使用一個 PostgreSQL 資料庫。本系統在同一資料庫中建立獨立的 `sixsigma` schema，讓六標準差資料與工業工程管理題庫原有的 `public` schema 分離。原有 `public.study_sessions`、`public.question_attempts`、`public.wrong_questions` 不修改、不共用。

六標準差專用資料表：
- `sixsigma.admins`
- `sixsigma.profiles`
- `sixsigma.progress`
- `sixsigma.study_sessions`
- `sixsigma.question_attempts`
- `sixsigma.wrong_questions`

## 啟用步驟
1. 在 Supabase SQL Editor 執行 `supabase/sixsigma-greenbelt-schema.sql`。
2. 在 Supabase Dashboard 的 API / Data API 設定中，將 `sixsigma` 加入 Exposed schemas（保留原有 public、graphql_public 設定）。
3. Authentication 啟用 Email/Password。若要 Google 登入，另須設定 Google OAuth Provider。
4. 在 Authentication > URL Configuration 加入 Redirect URL：
   `https://ycc0824-tech.github.io/Interactive-Question-Bank-for-Industrial-Engineering-Management/sixsigma/`
5. 先以管理者本人電子郵件註冊並完成驗證。
6. 在 SQL Editor 執行以下語句，將信箱換成管理者登入信箱：
   ```sql
   insert into sixsigma.admins(user_id)
   select id from auth.users
   where lower(email) = lower('YOUR_EMAIL@example.com')
   on conflict (user_id) do nothing;
   ```
7. 重新登入後，帳號狀態會顯示「唯一系統管理者」，管理後台即可查詢六標準差帳號、學習進度、作答紀錄及錯題。
8. 將六標準差互動題庫 HTML 部署為 `sixsigma/study.html`，由管理平台按鈕進入題庫。

## 權限與同步
- 一般使用者僅能讀寫自己的六標準差資料。
- 管理者名單只允許透過 Supabase SQL Editor 管理；前端沒有管理者註冊或升權功能。
- 管理者可查詢所有六標準差使用者資料；一般使用者無法讀取其他人的資料。
- 使用者在雲端平台登入後，可將同網域題庫的本機進度同步到雲端。
- 管理平台會將已掌握的錯題從雲端錯題表移除。
- 作答資料使用 Supabase Row Level Security（RLS）保護。

## 安全注意
- 前端僅使用公開 Publishable／anon key。
- 不可將 service_role key、資料庫密碼或 OAuth client secret 放入 GitHub。
- `sixsigma` schema 必須加入 Supabase Exposed schemas，否則前端無法透過 Data API 存取。
