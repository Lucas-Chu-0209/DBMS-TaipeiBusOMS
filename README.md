# DBMS-TaipeiBusOMS

大台北公車即時運營管理系統 — 資料庫管理系統期末專題。

- ERD：[dbdocs](https://dbdocs.io/ryan-tang/taipei-city-bus-management-system?view=relationships)
- `database/`：MySQL schema（`01_schema.sql`）、DBML（`schema.dbml`）與資料快照（`taipei_snapshot.json`）
- `design/`：ERD 圖檔（`ERD.svg`）與設計草稿（`資料庫管理系統 期末作業.pdf`）
- `queries/`：SQL 查詢指令
- `report/`：LaTeX 期末報告（[資料庫管理系統期末專題報告.pdf](report/資料庫管理系統期末專題報告.pdf)）

## 編譯報告

```bash
cd report && latexmk main.tex
```
