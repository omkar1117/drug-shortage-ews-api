# Drug-Shortage EWS: build status

Last updated: 2026-12-17 (kept current by the lead session as agents report)

## Phases

| Phase | Status | Notes |
|---|---|---|
| P0 Foundations | ✅ Passed | |
| P1 Outcome labels | ✅ Passed | 474 onsets in 379 families; decisions D14–D16 |
| P2 Ingest + quality | ✅ Passed | 19+ sources; known data gaps recorded in D18 |
| P3 Entities, NLP, evidence | ✅ Passed (with conditions) | gate v3, 2026-12-17 (707461c) |
| Service split (D21) | ✅ Passed | gateway :8000, services :8101–8105, each with an MCP |
| P4 Features + leakage test | ✅ Passed (with conditions) | gate report committed; 0 leaks in 1,357 raw recomputes + full-panel sh/rc | A: panel, feature framework, non-P3 features, leakage test. B (after P3 passes): supplier and NLP features. C: P4 gate |
| P5 ML model | ✅ Passed (with conditions); wrap-up running | ensemble chosen by a rule fixed in advance; spec h12 0.0239 vs rule 0.0069 (+0.017, CI>0); over-predicts ~2.7× |
| P6 Sign-off | ✅ Passed (with conditions) | gate v3 2026-12-17; C1 secret rotation + C5 watchlist republish await user; C4 chat golden items → P7 |
| P7 Hardening, monthly cycle | 🔄 Started | |

## Agents running

| Agent | Work | Status |
|---|---|---|
| P3 fix: suppliers, links, FEI | | ✅ done: 200-link precision 1.000; sterile coverage 44.3%→66.6% (D22: 70% unreachable, ~27% of labels have no plant section); strict vs known sole supplier; Eriochem and Evonik fixes; McPherson recall miscount fixed (72c53ba) |
| P3 fix: NLP gold, kappa, dates | | ✅ done (160af2c): kappa on the held-out half 0.847/0.742/0.834; date errors 339→0; all 583 Form 483s embedded; evidence recall@10 0.832 hybrid (scored with unjudged new documents removed; 0.594 counting them). Open: Form 483 v2 relabel 1,308/3,894 |
| Chat grounding + platform minors | | ✅ done: chat golden (40 questions): tools 100%, post-check 100%, claim match 100%, grounded 37/40. Gateway errors, compose secrets, ews_ro locked out of chat_log (0018), MCP arg checks, WarnSync scheduler healthy |
| RecallSync | full openFDA records, internal recall detail, UI drawer | ✅ done: 18,206 recalls, 3,617 with an FEI, 7,740 with a family, 192 announcements (190 extracted, 143 linked). No api.fda.gov links (grep tests in all 3 repos) |
| fda-ingest-service (D23) | | ✅ done (8cfa3ed; UI 737c548): :8106, 21 sources, MCP ews-ingest, one fda.gov gate, all 19 ingest DAGs trigger it, Pipeline page shows sources. media/104849 = a Form 483 (RAM Pharma, 2017), already loaded. New source form483_fy_observations fills the CFR crosswalk (463 rows; all 36,833 citations match) |
| NLP relabel | | ✅ done (e3d82aa): 3,894/3,894 on f483_cat_v2; all 36,833 citations categorised; kappa unchanged |
| P3 verifier: entities | | ❌ FAIL on 1 item (recall attribution through non-manufacture links; fix running). Everything else PASS: precision 70/70, D22 holds, sole supplier 20/20, Eriochem, DB integrity (amcheck 66 indexes OK), time rules 45/45, kappa recomputed, dates, chat 5/5 rows correct. 7 conditions for P4 |
| P3 verifier: NLP + evidence | | ✅ PASS with conditions: all documents embedded; search time rule 260/260; 103 orphan docs unreachable (cleanup); diversity rule bug at k≤2; only 22.6% of citation rows are v2 |
| NLP small fixes + D24 | | ✅ done (b504ccd, 2e77730): diversity rule off for k<3; recall@10 hybrid 0.857 (raw = condensed); 73 new judgments; heparin_particulate is a real 0.0 (open ranking weakness); 103 orphans pruned; strict `<` in asof, evidence, services, recall detail. Needs a container rebuild |
| Fix: recall attribution + '/' ids | | ✅ done (204823c, ba4bf82, 69c1645, 9124d8e): 0 pairs without a manufacture link on the recall date (was 796); multi-facility recalls 304→86 (83 flagged ndc_ambiguous); D-0296-2023 Sentara unlinked; chat keeps the row's own FEI; tool error ≠ 'no data'; '/' family ids work |
| P3 verifier: chat + platform | | ❌ FAIL (narrow): chat still cites misattributed heparin recalls (D-0097-2023, D-0296-2023); same-day rows visible (asof uses <=); golden set too lenient; inline secrets in RecallSync/WarnSync compose. PASS: ports local-only, recall page, fda-ingest, no source rows leak |
| P4 chunk A | | ✅ done (8e2bcb1): 649,967 family-months, 5,082 families; y6 0.50%, y12 1.28%; leakage tests 9/9 (recompute, guard audit, perturbation, label isolation, reproducibility); onset md5 unchanged |
| P5 chunk A | | ✅ done (df954af, 3f6ffc0): `make train`; extended h12 AUPRC GBT 0.022 vs rule 0.0105 (+0.0116 CI>0), Liu 0.030; spec period (2023+) not distinguishable; over-predicts after 2023; chunk B features add ~0 |
| P5 chunk B | | ✅ done (ed05f8b, d17d6a7): spline-Liu + monotone GBT + history ensemble, Platt-12; builder recommends serving as a ranking; Dashboard inspections would add +0.006 h12 (GBT) |
| P5 verifier | | ✅ PASS with conditions (1b78420): serve as ranking only; P6 conditions recorded |
| P5 wrap-up | | ✅ done (API 2fa3893, 746077c; UI 4e52ea5): D25 in both repos; hazard h12 0.0119 vs ensemble 0.0239 (diff not distinguishable, selection stands); sensitivities: no measurable change; calibration plot in MLflow run c16db02c; band table in ml.risk_band (0024): h12 top1 3.7% [1.1,7.6], top5 1.7%, top10 0.7%, lower 0.2% (2023–2025-10). Caveat: 28/29 top-1% hits are 2023; 2024–25 top-1% 0.23%. Recalibration: ±30% bar NOT met (best 1.3–2.7×) → percentages stay hidden; recheck when post-2023 labels close |
| P6 serving | | ✅ done (API 165ed85; UI fdf76f4, 0f9201c, 0e31312): ensemble served as ranking, 3,774 families; bands top_1/5/10/lower; hit rates show 'not yet available' until P5 wrap-up fills ml.risk_band; up-only drivers linked to evidence; open_span exclusion; rule baseline selectable. Chat still shows % → sent to P6 conditions agent |
| P6 conditions | | ✅ done (API e96e63a, cae5f3f, 95c330c, 9cb19aa, 7b0546f, e62d334, 74d76e2; UI 4887cc5, db9cf31, 57a428a): uncertain-site recalls badged and counted apart; chat gives true recall totals and rank/band, never % (chat golden v7: 46 q, tools/post-check/claims/counts 100%, grounded 41/46); Pipeline chunk n/N. Open: 5 fallbacks, tighter product naming, other v2 chat items |
| P6 sign-off verifier | | ❌ FAIL on 5 narrow fixes (3e5a32c): F1 band hit rate lacks interval + 2023 caveat; F2 'sole supplier' at partial coverage (D22); F3 chat says 'not scored' for families in active shortage; F4 Runs page lacks backtest metrics + MLflow link; F5 one UI e2e test. Everything else verified (ranks/bands, drivers, open_span, recall counts, chat sample, ports, secrets, 13 pages live, tests). P7 conditions C1–C4 |
| P6 fix A | | ✅ done (API e25cb2f, 1837236; UI 182d8c0): band rate per 1,000 with 95% interval, period and 2023 vs 2024-on split (top 1%: 28/350 vs 1/427); chat says why an active-shortage family is unranked; chat golden v8 50 q all gates met, grounded 44/50; e2e 29/29. Note: 3 API tests read the real .env (fail since dashboard keys added) |
| P6 re-check (v2) | | ❌ FAIL on 2 small items (54bf3d1): Family page says 'Model not yet run' for active-shortage families; 3 tests read the real .env. F1–F5, C2, C3 verified; 18 live pages clean. Conditions C1 (secret rotation), C4 (chat golden items), C5 (stored watchlist driver text needs republish) |
| P6 final fixes | | ✅ done (API b16f815; UI 4e7de74): Family page says 'Not ranked: in an active shortage since …' (carboplatin Apr 28, 2023); unit tests isolated from real .env credentials; API tests 1010/1010, UI vitest 99/99, e2e 31/31 |
| P6 final check (v3) | | ✅ PASS with conditions C1, C4, C5 |
| P7 ops + bring-up | | ✅ done (1d30739, 0d36683, 2e003ab): make up-all/down-all/lite/full/health; fixed Airflow password from .env; monthly_cycle DAG (plan→ingest→outcomes→nlp→features→score→publish→monitor; no republish without approval); 1-slot pools, off-hours schedules, 23 DAGs unpaused (catch-up burst on next `make full`); backups 298 MB/52 s, restore test PASS (head 0024, 20 counts match); daily 03:30 LaunchAgent local.drug-shortage.backup; RUNBOOK |
| P7 monitoring + paper | monitor module + Runs panel, D26 (refit keeps model_version + bands), Runs minors, chat golden C4 items, make paper | running |
| Data Dashboard ingest | | ⛔ stopped at test: API returned 401 Not Authorized for the email/key pair (format and wiring checked OK). Nothing loaded. Likely the key in .env is not the Data Dashboard key (unchanged since before the user registered) or not yet active |
| P6 fix B | | ✅ done (API e0b854d, 39740d1, e7bb804; UI 473bf3b): 'sole supplier' only under strict D22 (327 families; others '1 known site, site data incomplete'); Runs shows backtest AUPRC + MLflow links; shortage postings link to dps.fda.gov, not api.fda.gov; risk-over-time is rank/band. Open: stored watchlist driver text needs a republish of run 4e089760 (blocked by permission check; awaiting user approval) |
| DB crash investigation | | ✅ done (acadbca): backends exited via SIGQUIT while connecting (sender unknown); not OOM, not shm, not parallel workers. Logging raised to catch the next one. Integrity clean (247 indexes). Compose secrets moved to .env in RecallSync (e867016) and WarnSync (38b44d7) |
| Chunked loading | | ✅ done (6c176d7): per-source chunks, ops.load_checkpoint, resume after a crash or kill, waits out DB drops (3 retries), one heavy load at a time, NLP runner --max-docs. Tested by killing the connection mid-load (same hash). Left: Pipeline 'chunk n/N' in the UI; 11 single-chunk sources (openfda_ndc 617k rows in one transaction) |
| P3 final re-check (v3) | | ✅ PASS with conditions |
| P4 prerequisites (entities) | | ✅ done (c5336a6): corporate-family table (Pfizer–Hospira etc. with deal dates); 4 Rocky Mount recalls restored; Sentara still excluded; 0 bad pairs; strict links in link_valid, suppliers, panel; coverage.py not a leak (D24) |
| P4 chunk B | | ✅ done (cb595dc): build 33de7d56 (p4b.2), 649,770 rows; supplier, HHI, site recalls (ambiguous counted separately), NLP categories pinned; leakage 10/10; md5 unchanged |
| P4 verifier | | ✅ PASS with conditions C1–C6 for P5 (masked months + 2-month embargo; sterile-injectable breakdown; Jan-2018 panel drop; OAI 90-day sensitivity, pre/post 2021-11, exclude wl_*; yearly bootstrap CIs; Liu/Khan baselines + MLflow) |
| Form 483 backfill | download Form 483 PDFs up to a 1.5 GB cap | ✅ done: 753 docs, 99.7% with FEI, 81.8% with text, 5.6% linked to an inspection (inspections end 2021-11) |

## Next

P6 conditions from the P3 gate (do later): attribution flag on timeline/chart/graph/event count; chat says 'N recalls (showing k)' with a golden count check; watchlist uses open_span; rotate RecallSync PG password.




1. Re-run the P3 verifier gate once the three P3 fix agents report.
2. Bring-up agent: `make up-all`, start the Airflow schedules, fixed Airflow password, FDA shortage reasons.
3. P4 → P5 → P6 → P7.

## Data notes

- Form 483: 753 of 2,084 human-drug 483s are loaded (the 1.5 GB cap was reached); the other 1,411 would need about 2.8 GB more. 137 are image scans with no text (no OCR installed). New postings won't load until `EWS_FORM483_MAX_BYTES` is raised.
- Raw data on disk: 2.7 GB of the 8 GB budget.

- Recalls: open at http://127.0.0.1:5173/recalls/<recall_number>. Left over: announcements 176/179 hit the Ollama timeout; FDA archive announcements not crawled; integration test test_golden_recall_floor stays red until the NLP agent commits its evidence changes.

## Waiting on you

- Approve rotating 3 local WarnSync secrets (SECRET_KEY, admin password, job token). They appeared in an agent's tool output; nothing was written to files or commits. Rotating means recreating the WarnSync api container.

- Data Dashboard: FDA rejected the email/key (401). Paste the Authorization-Key from the 'FDA Data Dashboard API Access Information' email into FDA_DASHBOARD_API_KEY (the current value predates the registration).
- Approve re-running the watchlist publish for run 4e089760 (refreshes stored driver text after the F2 fix).

## Log

- 2026-12-17: **P6 PASSED** (gate v3, with conditions C1, C4, C5). P7 started.

- 2026-12-17: Both P6 fix agents done. Lead rebuilt ews-app from 1837236 and recreated all 7 app containers (healthy; band split live). Data Dashboard test got 401 (key likely not the dashboard key). P6 re-check launched.

- 2026-12-17: P6 gate FAIL (5 narrow fixes). Two fix agents launched on non-overlapping files; lead rebuilds once after both, then re-check.

- 2026-12-17 15:40: P6 build done. Lead rebuilt ews-app from a clean archive of 74d76e2 and recreated all 7 app containers (all healthy, one image). P6 sign-off verifier launched.

- 2026-12-17 15:10: P5 wrap-up done; band hit rates live on the watchlist. Whole Docker stack stopped ~14:30 (not by an agent; swap ~10/11 GB at 15:09) and came back up. P6 conditions agent still running.

- 2026-12-17: Session restarted after Docker/Ollama went down. Stack back up (Airflow stopped to save memory; MLflow kept for P5). User decisions: descope GNN/hybrid/GNNExplainer (D25); show rank + risk band with hit rates, no percentages until ±30%/year recalibration. **P5 PASSED** (with conditions). Launched P5 wrap-up, P6 serving, P6 conditions agents.

- 2026-12-17: **P4 PASSED** (with conditions). P5 conditions C1–C6 sent to the P5 agent.

- 2026-12-17: P4 prerequisites done. P4 chunk B started. P5 told its current results are provisional (the feature build will change). Pending container rebuild for c5336a6 (strict link_valid in services).

- 2026-12-17: P4 chunk A done. outcomes/status_history.py still uses <= (one onset with available_from 2026-12-15); left alone to keep P1 labels; no P4 impact. P5 chunk A launched in parallel.

- 2026-12-17: **P3 PASSED** (v3, with conditions). Reports committed in 707461c. P4 prerequisites agent launched; relabel resumed in slices.

- 2026-12-17: Lead rebuilt ews-app from a clean archive of 9124d8e and recreated the gateway, 5 domain services and fda-ingest. All healthy. D24 live (D-0425-2026: 404 on 04-15, 200 on 04-16); slash-id explain returns 200. P3 v3 re-check launched.

- 2026-12-17: Chat verifier FAIL (narrow). Decision D24: strict `available_from < as_of` everywhere (NLP agent: asof.py and evidence; recall agent: chat). Recall agent also covers D-0296-2023 FEI resolution, golden expected/forbidden lists, product term, tool error ≠ 'no data'. Ops agent: compose secrets. UI header 'mlflow down' is expected in lite mode.

- 2026-12-17: Entities verifier finished. P3 is blocked only by recall attribution. P4 conditions recorded and sent to the P4 agent (one family universe; recall features use evt.recall.fei; supplier coverage flags; pin the 483 prompt version; fix the DB crash before long jobs).

- 2026-12-17: Lite mode (user request): stopped airflow, mlflow, RecallSync scheduler+mcp, WarnSync worker+beat with ./stack-mode.sh lite; Form 483 relabel paused. `./stack-mode.sh full` restores. Chunked, resumable loading assigned to the ingest agent.

- 2026-12-17: Entities verifier interim: precision, coverage/D22, sole supplier, Eriochem, D-0489 all PASS. The December drop is explained (scope filter applies from the refresh month only; P4 condition). FAIL-class: recall attribution through non-manufacture links. Fix agent launched. Mac under memory pressure: 19.3/20 GB swap used, load 29.

- 2026-12-17: At the user's request, split the P3 check into 3 parallel verifiers.

- 2026-12-17: At the user's request, started P4 chunk A in parallel with the P3 check. Form 483 relabel 2,568/3,894.

- 2026-12-17: fda-ingest-service finished. Known: Form 483 event_date uses the reading-room record date, not the issue date (D23 gap); the fda.gov gate does not cover CLI runs.

- 2026-12-17: Entity agent finished. Top 25 of the rule baseline changed (16/25 kept) after the strict sole-supplier rule. Open question: December scores 3,726 families vs ~4,250. P3 re-verifier launched.

- 2026-12-17: The crash killed the relabel run; it was resumed (1,752/3,894) and the nlp.* integrity checks are clean. The NLP job was not the trigger. Cause of the crash still unknown.

- 2026-12-17 03:39–03:41 UTC: EWS Postgres crashed (a database process exited with code 2) and recovered automatically. Gateway, services and :8106 checked OK afterwards. The three running agents were told to re-check and resume their work. Form 483 v2 relabel: 1,752 of 3,894 texts (4,261 was a per-citation count from the view).

- 2026-12-16: Chat fix agent finished. Sent to the entity agent: a failing supplier test (deoxycholic acid vs plazomicin) and the facility profile counting D-0489-2025 (Rocky Mount) under McPherson. The gateway rebuild for 4140ff3 is left to the ingest agent.

- 2026-12-16: User asked for all FDA sources to be downloaded as a service. Launched the fda-ingest-service agent (D23, port 8106).

- 2026-12-16: NLP fix agent finished (160af2c). P1/P2/P3 acceptance suites pass; lint and unit pass.

- 2026-12-16: P3 progress. 200-link precision 1.000 (2f2c546). DailyMed set ids by NDC to raise sterile link coverage (2e0da90). NLP kappa on the held-out test half: warning letters 0.847, Form 483 0.742, recalls 0.834, all ≥0.6 (uncommitted). Chat golden re-run partial, 15 questions done.

- 2026-12-16: RecallSync agent finished. Lead checked: /api/recalls/D-0425-2026 returns the full record with no api.fda.gov outside sources; the UI page returns 200.

- 2026-12-16: Recall detail is served internally. RecallSync stores full openFDA records (fc65f3c). Gateway has GET /api/recalls/{n} (83163df). Migration 0019 rewrites the stored api.fda.gov links (043ea13). The UI recall drawer is live (02d2a0e, a6b73c0). Chat recall search now respects the facility, and the claim-to-citation check is in (944fcfc, dde1c96, de071e7). The chat golden-set re-run is still going.

- 2026-12-16: Form 483 backfill finished at the cap (commits 40e0ff6, 6dd9dcc). The Airflow image was rebuilt, so the NADAC and Form 483 DAGs load. Two bad 0201 dates fixed.

- 2026-12-16: P3/architecture verifier: service split passed, P3 failed. Three fix agents launched.
- 2026-12-16: User asked for recall data to be served internally, with no live api.fda.gov links. Added to the RecallSync agent.
- 2026-12-16: Chat fix agent paused on a long-running step; no final report yet.
