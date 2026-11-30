# 六標準差綠帶互動題庫｜GitHub Pages + 獨立 Supabase

部署位置：
https://ycc0824-tech.github.io/Interactive-Question-Bank-for-Industrial-Engineering-Management/six-sigma-green-belt/

## 架構
- GitHub Pages：題庫前端與版本管理。
- Supabase Auth：六標準差專用帳號註冊、登入及登出。
- Supabase Database：同步個人答案、錯題及模擬測驗紀錄。
- 本人專屬管理後台：僅具有 app_metadata.role = admin 的本人帳號可查詢六標準差帳號與學習狀態。

## 資料隔離
本系統使用全新、獨立的 Supabase 專案；帳號與學習資料不與職業安全衛生或其他題庫共用。資料表以 ssgb_ 為前綴。

## 啟用步驟
1. 建立新的 Supabase 專案，專供六標準差綠帶題庫使用。
2. 在新專案 SQL Editor 執行 supabase-schema.sql。
3. 將新專案 Project URL 與 Publishable Key 填入 config.js。
4. 在 Supabase Authentication 設定 Site URL 與 Redirect URL 為本文件開頭的網站網址。
5. 網站部署後，以六標準差專用 Email／密碼註冊本人帳號。
6. 回到 SQL Editor，將 SQL 檔最後的管理者授權語句取消註解、填入本人登入 Email 並執行。
7. 登出再登入，本人專屬管理後台按鈕即可顯示。

## 權限
- 考生只能讀寫自己的紀錄。
- 管理者可查詢所有六標準差帳號與學習狀態，後台不提供修改考生資料功能。
- 管理者身分由 Supabase app_metadata 驗證，前端不能自行設定。
- 不設置教師或其他管理者角色。
- 前端僅使用 Publishable Key；不得放入 Secret Key、service_role Key 或資料庫密碼。

## 檔案
- index.html：300 題互動題庫、雲端登入、跨裝置同步、本人管理後台。
- config.js：新 Supabase 專案公開設定。
- supabase-schema.sql：專屬資料表及 RLS 權限政策。
