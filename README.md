# DBMS-TaipeiBusOMS

臺北市公車營運管理系統（Taipei Bus Operations Management System）— 資料庫管理系統期末專題專案。

## 專案結構

```text
DBMS-TaipeiBusOMS/
├── .vscode/
│   └── settings.json           # VS Code LaTeX Workshop 設定（XeLaTeX + minted）
├── database/
│   ├── 01_schema.sql           # MySQL 9.7.4 建表語法（20 張表、26 個 Foreign Keys）
│   ├── schema.dbml             # DBML ERD 定義檔（可匯入 dbdiagram.io）
│   └── taipei_snapshot.json    # 臺北市公車路線、站牌與車輛資料快照
├── queries/                    # SQL 查詢指令（依簡單 / 中等 / 進階分類）
└── report/                     # LaTeX 期末書面報告（支援繁體中文）
    ├── main.tex                # 主文件
    ├── setup.tex               # 版面、字體（IBM Plex + Noto CJK TC）與程式碼區塊樣式
    ├── .latexmkrc              # latexmk 編譯設定
    ├── figures/                # ERD 與 MySQL 執行結果截圖
    └── sections/               # 各章節內容
```

## 編譯期末報告（LaTeX）

### 方式一：VS Code LaTeX Workshop（推薦）
1. 安裝 VS Code 擴充套件 **LaTeX Workshop**。
2. 開啟 `report/main.tex` 或 `report/sections/` 下任一章節檔案，按 `Ctrl+S` 存檔即可自動以 `XeLaTeX + shell-escape` 編譯並預覽 PDF。

### 方式二：終端機指令
```bash
cd report && latexmk main.tex
```
