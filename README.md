# Production planning and margin

[Open the live demo](https://varun-sap-process-lab.vercel.app/sap-s4hana-enterprise-erp.html) · [Explore all eight simulations](https://varun-sap-process-lab.vercel.app/)

## Browser walkthrough

Choose 10,000 or 100,000 generated cases. Open case 1, select **Try correction**, compare the calculated result, change the review stage and save. Reload to check persistence, then undo the change. Filter by status or case ID before exporting a CSV.

The browser uses its own deterministic generator and local storage. Each dataset size has separate history. Use synthetic inputs only. The Python application below uses an independent SQLite database. The browser keeps document identifiers fixed and uses unique references. Use SQLite for duplicate-key scenarios where applicable.

Independent SAP workflow simulation using Python and SQLite. All fixtures are synthetic. No SAP tenant, proprietary APIs or live postings are involved.

## Business requirement

Compare plant stock with bill-of-material demand, calculate replenishment and post the simulated sale only when supply covers the order.

## Run locally

Use Python 3.11+ with SQLite JSON and window functions. No packages to install.

    python -m unittest -v
    python app.py

Open http://127.0.0.1:8080 and stop with Ctrl+C. Run one workspace at a time. On the first launch, use python app.py 100000 for a larger batch. Subsequent runs reuse demo.db. Back it up before changing the schema. This is a single-user local demo without authentication.

## Acceptance walkthrough

1. Inspect the newest case. Expect **Replenish** and purchase_qty = 30.
2. Edit that case and set **components_in_stock** to **300**. Expect **Released**.
3. Filter by the new status, export the results and verify the latest audit entry. Adding a second copy may affect duplicate checks.

## Design

The form validates whole nonnegative numbers. Monetary inputs use whole INR. Each SQLite transaction writes a case and a trigger records its values. The report view in schema.sql computes results on demand. The dashboard and CSV share this view. Large batches can make interactive queries slower. Input order is orders, units_per_order, components_in_stock, unit_cost, sale_price.

The generated scenarios intentionally include inconsistent inputs for exception testing. Business rules are simplified assumptions for this exercise. Review them with process owners before any real implementation.
