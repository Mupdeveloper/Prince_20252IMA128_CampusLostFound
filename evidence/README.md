# Execution evidence

The text files capture the Oracle 21c XE run and APEX 24.2 browser checks. Diagrams are in `docs/design/`. SQL*Plus output images in `screenshots/` are formatted excerpts of the transcripts. APEX images are browser screenshots from the running application.

- The campus demo comprises fictional workflows and a synthetic survey import.
- The NPA source profile and Oracle reconciliation came from the supplied CSV.
- The live policy ran with the Kigali clock on Monday, 30 November 2026. The separate weekend replay temporarily used a Sunday date in the isolated verification database and then restored Kigali time.
- Oracle recorded port 5502 for EM Express. Browser login remains unverified in this environment because its TLS handshake closed.
- Raw Oracle SQL traces are out of the archive. Their formatted TKPROF output is in `trace/`.
