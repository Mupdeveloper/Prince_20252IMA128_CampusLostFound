---
title: "Campus Lost and Found"
subtitle: "A first-project guide to Oracle Database, APEX and GitHub"
author: "Mukunzi Prince · 20252IMA128 · Group B (Tuesday) · AUCA INSY 8311"
lang: en
---

# 1. Your starting point

You will build a local campus lost-and-found app. Students can search for found items and submit claims. Officers review claims and record verified handovers. Oracle Database stores the data, and Oracle APEX provides the pages you use in your browser.

The main walkthrough uses **Windows 10 or 11 on an x64 computer** and **PowerShell**. If you are following along on Linux with Docker, start with [the Linux setup](#linux-setup), then use the main sections for the SQL and browser steps. If your lecturer provides an Oracle lab, check [the school-lab instructions](#school-lab) first.

## 1.1 Download and extract the files

1. Download `Campus_Lost_and_Found_Project.zip`. If you are viewing the file in the Codex desktop app, open it and use **Save as…**. Save it where you can find it, such as **Downloads**.
2. Also save your original `NPA_OP1.csv`. Keep the CSV in **Downloads** for now. The project ZIP already includes a small practice survey named `survey_demo.csv`.
3. Open **File Explorer** with **Windows key + E**. Go to **Downloads**, right-click the ZIP, and choose **Extract All**. If File Explorer shows only a few options, use **Show more options** first.
4. In the extraction dialog enter a destination under your Windows user folder, such as `C:\Users\YourWindowsName\campus-lf`. Replace `YourWindowsName` with the actual name shown under `C:\Users`. Click **Extract**.
5. Open the extracted `insy8311-capstone-20252ima128` folder. You should see `README.md` alongside folders named `apex`, `database`, `docs`, `data`, `evidence`, and `trace`. This is the **project root**. If you see another folder with the same name, open it until you reach the folder containing `README.md`.

### What each folder is for

| Open this | What you will find |
|---|---|
| `README.md` | The entry point for the project and a map of the files |
| `docs/` | This guide, the proposal, diagrams, presentation, and final report |
| `database/` | Scripts that set up Oracle, define tables, load data, and run checks |
| `plsql/` | Rules for registering items, evaluating claims, handing items over, and recording audit activity |
| `apex/f128.sql` | The export that installs the browser interface |
| `data/` and `scripts/` | The practice survey, loader settings, and the Python CSV adapter |
| `evidence/`, `screenshots/`, `trace/` | Outputs captured when the project was built and tested |

## 1.2 Know where to type each command

- **PowerShell** is your Windows terminal. Open the **Start** menu, type **PowerShell**, and select **Windows PowerShell**. Its prompt looks like `PS C:\...>`. Use it for changing folders, starting Oracle tools, and running Git.
- **SQL*Plus** is a program you start from the terminal to talk to Oracle. Once connected, the prompt reads `SQL>`. Use it for SQL, commands such as `SHOW CON_NAME`, and running files with `@`.
- **Chrome or Edge** is where you open APEX, diagrams.net, and GitHub. Paste browser addresses into the address bar at the top.
- **File Explorer** is where you extract ZIPs, see folders, and choose a file to import. Use Notepad or another text editor to examine `.sql`, `.md`, and `.txt` files.

Copy the commands inside each code box. A long command may wrap visually in the PDF. Use the Markdown copy of this guide if you want to copy that command as one line. Leave the displayed prompt, explanatory text, and backticks out of what you type. Press **Enter** after each command. If Oracle asks for a password, type it and press **Enter**. The terminal can hide all the characters as you type.

SQL statements such as `SELECT ...` end with a semicolon. SQL*Plus commands such as `SHOW CON_NAME`, `EXIT`, and `@database/setup/01_verify_archivelog.sql` go on their own lines. A slash alone on a line runs the PL/SQL block you just entered. Keep the slash when the example includes one.

## 1.3 Open a terminal in the right folder

With the project root open in File Explorer, click the address bar, type `powershell`, and press **Enter**. A PowerShell window opens in that folder. Run:

~~~powershell
Get-Location
Get-ChildItem -Name
Test-Path .\README.md
~~~

The last answer should be `True`. If it is `False`, return to File Explorer and open the folder with `README.md`. Or, in PowerShell, use `Set-Location 'C:\path\to\your\project'` with your actual path inside the single quotes.

Run the following once from the project root. It stores the location for this terminal window and creates a folder next to the project for your own logs and screenshots.

~~~powershell
$Project = (Get-Location).Path
New-Item -ItemType Directory -Force ..\lab-results, ..\local-data
~~~

In this window you can return to the project root with `Set-Location $Project`. A newly opened terminal needs its own `$Project = (Get-Location).Path` command from the project root. The `..` at the start of a path means the folder one level above the current one.

# 2. Install the software

This project was verified with **Oracle Database 21c XE**, **APEX 24.2**, and **ORDS 24.4**. Use these versions for the closest match to the screenshots. Allow enough local storage for the Oracle installation, datafiles, and archives. Around 20 GB of free disk space is a practical starting point for the standalone lab.

## 2.1 Oracle Database 21c Express Edition on Windows

1. Open the Oracle XE download page, find **Oracle Database 21c Express Edition**, and choose the **Windows x64** download. Sign in or accept the license if Oracle prompts. [Oracle XE downloads](https://www.oracle.com/database/technologies/xe-downloads.html)
2. In **Downloads**, right-click the Oracle installer ZIP and choose **Extract All**. Open the extracted folder. Right-click `setup.exe` and choose **Run as administrator**. Approve the Windows prompt.
3. Click **Next**, accept the license, and continue. You can keep the suggested Oracle installation location. Note it so you can find the Oracle files later.
4. On the database password screen choose a strong password you can retrieve later. The installer uses this for accounts such as `SYS` and `SYSTEM`. Keep it private. Click **Next**, then **Install**.
5. Wait for the successful installation screen. Choose **Finish**. The XE installer normally starts the local database and listener for you. [Oracle XE Windows installation instructions](https://docs.oracle.com/en/database/oracle/oracle-database/21/xeinw/)
6. Open a **new** PowerShell window and run the three checks below. A new window picks up changes the installer made to `PATH`, the list of folders Windows searches for commands.

~~~powershell
Get-Command sqlplus, sqlldr, tkprof
sqlplus -V
Test-NetConnection localhost -Port 1521
~~~

`Get-Command` should find all three tools. SQL*Plus should report version 21, and the last line of the port check should show `TcpTestSucceeded : True`. If a tool is missing, close and reopen PowerShell. If it still fails, find the Oracle `dbhomeXE\bin` directory, open it in File Explorer, and use the directory you found in the following line:

~~~powershell
$env:Path = 'C:\actual\path\to\dbhomeXE\bin;' + $env:Path
~~~

That line affects the current PowerShell window. If port 1521 fails on a local installation, press **Windows key + R**, enter `services.msc`, then look for **OracleServiceXE** and an Oracle service ending in **TNSListener**. They should show **Running**. On a lab machine, ask the administrator before changing services.

## 2.2 Python, Java, and Git

1. Install **Python 3 for Windows**. With the traditional Windows installer, select **Add python.exe to PATH** and choose **Install Now**. Python cleans the source CSV into the small file SQL*Loader can read. [Python for Windows](https://www.python.org/downloads/windows/)
2. Install **JDK 21 for Windows x64**. Choose a package with an installer, such as the x64 MSI. ORDS uses Java to serve the APEX pages. [Oracle Java downloads](https://www.oracle.com/java/technologies/downloads/#java21)
3. Install **Git for Windows**. The usual installer defaults are suitable. Keep **Git Credential Manager** selected if offered for browser sign-in when you push to GitHub. Git records the files you submit. [Git for Windows](https://git-scm.com/download/win)
4. Open a new PowerShell window. Run the checks below. If `py` is unavailable, try `python --version` and use `python` anywhere this guide shows `py`.

~~~powershell
py --version
java -version
git --version
~~~

If Java is missing, check Windows **Settings → Apps → Installed apps** for the JDK and reopen the terminal. You can also use the full path to the installed `java.exe` in the JDK's `bin` folder.

## 2.3 Download and extract APEX and ORDS

Give the Oracle tools their own folder. In PowerShell, run:

~~~powershell
$Tools = Join-Path $env:USERPROFILE 'capstone-tools'
New-Item -ItemType Directory -Force $Tools
~~~

1. Download **APEX 24.2**. Extract the archive into `capstone-tools`. Find `apexins.sql`. The folder that directly contains it should also contain the `images` folder and `apxchpwd.sql`. The examples use `capstone-tools\apex`. [Download APEX 24.2 ZIP](https://download.oracle.com/otn_software/apex/apex_24.2.zip) · [Oracle APEX downloads and archives](https://www.oracle.com/tools/downloads/apex-downloads/)
2. Download **ORDS 24.4** using Oracle's prior release downloads. Create a folder named `ords` inside `capstone-tools`, then extract the ORDS ZIP into it. Locate `bin\ords.exe` and `ords.war`. If another wrapper folder appears, go inside it and use its actual path. [Download ORDS 24.4 ZIP](https://download.oracle.com/otn_software/java/ords/ords-24.4.0.345.1601.zip) · [Oracle ORDS downloads and archives](https://www.oracle.com/database/sqldeveloper/technologies/db-actions/download/)
3. Keep these vendor ZIPs out of the project folder on GitHub. Keep the extracted APEX `images` folder. ORDS needs it to load the styles and icons.

Check the folder names before moving on:

~~~powershell
$Tools = Join-Path $env:USERPROFILE 'capstone-tools'
$ApexHome = Join-Path $Tools 'apex'
$OrdsExe = Join-Path $Tools 'ords\bin\ords.exe'
Test-Path (Join-Path $ApexHome 'apexins.sql')
Test-Path (Join-Path $ApexHome 'images')
Test-Path $OrdsExe
~~~

All three should say `True`. If a line says `False`, find the file in Explorer and update `$ApexHome` or `$OrdsExe` to the actual path.

## School lab {#school-lab}

If you have a lecturer-provided Oracle server, ask for the **hostname**, **listener port**, **project PDB service name**, **Oracle login**, and **APEX/ORDS browser URL**. Ask which steps you are expected to run yourself. A managed lab may already have the database or APEX installed.

In this guide, `localhost` refers to the computer where you run the command or open the browser. Replace it with the lab's hostname where applicable. For server-level actions such as `SHUTDOWN IMMEDIATE`, use a dedicated training instance you administer or have the lab administrator perform the provisioning. The application import, schema, and data steps use the project's service and schema credentials.

# 3. Read the proposal and diagrams

1. Open `docs/phase1_presentation.pdf`. Read the problem slide first. On campus, loss reports can be scattered across chats and notice boards. A searchable catalog and a record of who approved each claim address that problem.
2. Open `docs/phase1_proposal.md` in a text editor. Review who reports items, who can make an ownership decision, and which figures appear on the dashboard.
3. Open `docs/design/phase2_business_process.png`. Follow the arrows from the student or staff member to the officer. Then follow the Oracle lane to see where a write is allowed or denied and logged.
4. Open `docs/design/phase4_erd.png`. Start at `ITEM_REPORT`. Trace its lines to category, campus location, and reporter, then move to `CLAIM` and `HANDOVER`. A **primary key** identifies a row. A **foreign key** points to a row in a related table.
5. To edit either diagram, open diagrams.net, choose **Device**, then use **File → Open From → Device** and choose the matching `.drawio` file under `docs/design`. Save a copy if you want to experiment with the layout. [diagrams.net editor](https://app.diagrams.net/)

The project uses three sets of data. The practice survey has **320 synthetic responses** after cleaning. The demo workflow creates **36 fictional campus reports**. Your **NPA_OP1.csv** contains separate found-property notices from Taiwanese police agencies and appears on the **Source data** page. Each set serves a different purpose.

# 4. Set up your Oracle database

A **CDB** is the main database container. A **PDB** is an isolated database inside it. You will create a PDB named `b_20252ima128_prince_lf_db`. A **schema** belongs to a database user and holds their tables and program code. The project schema is `prince_admin`.

| Account | Where you use it | Password |
|---|---|---|
| `SYS` as SYSDBA | SQL*Plus on the server for database setup and APEX installation | Set by the Oracle installer or lab administrator |
| `PDB_SEED_ADMIN` | The initial local administrator created by the PDB script | Chosen when script 02 prompts |
| `PRINCE_ADMIN` | SQL*Plus and SQL*Loader for project tables and scripts | Chosen when script 03 prompts |
| `ADMIN` | The APEX **Administration Services** browser page | Chosen when `apxchpwd.sql` prompts |
| `LF_BUILDER` | The APEX workspace and **App Builder** | Chosen when you create the workspace developer |
| `DEMO_STUDENT`, `DEMO_OFFICER`, etc. | The application's sign-in page | Chosen when you create each demo user |
| `LF_APEX` | The schema APEX uses to run this app's code | The script creates a schema without a password |

## 4.1 Connect and check the database

On Windows, open PowerShell in the project root and run:

~~~powershell
sqlplus / as sysdba
~~~

At `SQL>`, run:

~~~sql
SHOW CON_NAME
SELECT name, open_mode, log_mode FROM v$database;
SHOW PARAMETER db_create_file_dest
SELECT name FROM v$datafile WHERE con_id=1 AND file#=1;
~~~

Expect `CDB$ROOT`, the database name `XE` on a local XE install, and `READ WRITE`. If you start in a different container, enter `ALTER SESSION SET CONTAINER = CDB$ROOT;` as SYSDBA, then check again. The last query shows the path to Oracle's main datafile. Use it to locate an existing Oracle-writable data directory.

If `sqlplus / as sysdba` gives `ORA-01031`, check that you are on the Oracle server itself and signed in as a user authorized to administer Oracle. On Windows, retry from **Run as administrator** using the user who installed Oracle. If the Oracle DBA group has just been granted, sign out of Windows and sign back in. On a school server, ask the lab administrator.

## 4.2 Set the data and archive locations

When `db_create_file_dest` already points to a writable Oracle-managed directory, keep that value. If it is blank, choose the existing parent data folder from the previous query. For example, if the datafile is under `C:\app\alex\product\21c\oradata\XE`, use `C:\app\alex\product\21c\oradata`. In SQL*Plus set that folder with a command like this, after replacing the example path:

~~~sql
ALTER SYSTEM SET db_create_file_dest =
  'C:\app\alex\product\21c\oradata' SCOPE=BOTH;
~~~

**ARCHIVELOG** mode preserves copies of completed redo logs, which record database changes. If the database already says `ARCHIVELOG`, go to section 4.3. If it says `NOARCHIVELOG` and this is your dedicated practice database:

1. In File Explorer, open the Oracle data folder you just identified. Create a folder named `lfarchive` there using **New → Folder**. The Oracle database service needs write access to it. On the Linux Docker route, the appendix gives the matching `mkdir` command.
2. In the following SQL*Plus command, replace the example path with that archive folder. Run it before restarting the instance.

~~~sql
ALTER SYSTEM SET log_archive_dest_1 =
  'LOCATION=C:\app\alex\product\21c\oradata\lfarchive'
  SCOPE=BOTH;
~~~

3. In the same `SQL>` session, run the following one line at a time. The first command temporarily stops connections to your dedicated instance. Wait for each command to finish.

~~~sql
SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ARCHIVE LOG LIST
~~~

Expect **Archive Mode** and **Automatic archival Enabled**. An error with `ORA-16032`, `ORA-19800`, or an invalid destination usually points to the path or permissions. Inspect the reported path before continuing. Keep enough space for Oracle to write archive files while you install APEX and test the project.

## 4.3 Run the three PDB setup files

Start SQL*Plus from the **project root** as SYSDBA if your session is closed. At `SQL>`, run each file in this order. Wait for each output before moving on.

~~~sql
SHOW CON_NAME
@database/setup/01_verify_archivelog.sql
@database/setup/02_create_pdb.sql
@database/setup/03_tablespaces_and_user.sql
~~~

1. `01_verify_archivelog.sql` checks the database mode. Proceed when it shows `ARCHIVELOG`. This script can exit SQL*Plus on failure. Fix the cause, reopen the session, and repeat this check.
2. `02_create_pdb.sql` prompts for the password for `PDB_SEED_ADMIN`. Choose and record a private local password. The script creates the PDB, opens it, and saves its state so it reopens with the instance. Expect `B_20252IMA128_PRINCE_LF_DB` and `READ WRITE`.
3. `03_tablespaces_and_user.sql` switches into that PDB. It prompts for the password you want to use for `PRINCE_ADMIN`. For these setup prompts, avoid a literal double quote or ampersand in the chosen password because the files use SQL*Plus variable substitution. Expect `LF_DATA`, `LF_IDX`, and `LF_TEMP` to show `ONLINE`. These hold tables, indexes, and temporary work respectively. Check for `PRINCE_ADMIN` and HTTPS port `5502` at the end.
4. Type `EXIT` to return to PowerShell. Test your new project login:

~~~powershell
sqlplus prince_admin@//localhost:1521/b_20252ima128_prince_lf_db
~~~

5. At the password prompt, enter the **PRINCE_ADMIN** password from step 3. At `SQL>`, check:

~~~sql
SHOW USER
SHOW CON_NAME
EXIT
~~~

You should see `PRINCE_ADMIN` and the project PDB. If you see `ORA-12514`, check the service name for a typo. From a SYSDBA session in `CDB$ROOT`, use `SHOW PDBS` to check that the project PDB is open and `ALTER SYSTEM REGISTER;` to refresh listener registration. Use the troubleshooting section for password or file errors.

For Phase III monitoring, use `https://localhost:5502/em` in the browser on the database host. If login is offered, use the project PDB and your authorized Oracle account. The original Oracle lab returned port 5502 in SQL and closed the browser's TLS connection, so its EM Express browser login remains unverified. The app later uses a separate ORDS address on port 8181.

# 5. Create the project tables

The schema installer creates the tables, named constraints, reporting views, and reference-data tables. It runs several other files from the `database` folder.

1. In **PowerShell** at the project root, run `Set-Location database`.
2. Start SQL*Plus and ask it to run the installer. Enter your `PRINCE_ADMIN` password when prompted.

~~~powershell
sqlplus prince_admin@//localhost:1521/b_20252ima128_prince_lf_db '@install_schema.sql'
~~~

3. Wait for messages such as **Table created**, **Table altered**, and **View created**. If you are left at `SQL>`, verify the installation:

~~~sql
SHOW CON_NAME
SELECT table_name FROM user_tables
ORDER BY table_name;
SELECT view_name FROM user_views
ORDER BY view_name;
EXIT
~~~

Look for tables such as `ITEM_REPORT`, `CLAIM`, `HANDOVER`, `HOLIDAYS`, and `NPA_PICKUP_MONTHLY`. Look for views such as `VW_OPEN_FOUND_ITEMS` and `VW_RECOVERY_OUTCOMES_SUMMARY`. The views feed the APEX pages. In PowerShell, run `Set-Location ..` to return to the project root.

The project adds its search indexes later so you can measure the same search before and after indexing. Complete section 8 before installing the security triggers.

# 6. Load both CSV datasets

A **staging table** is a temporary landing area for imported data. **SQL*Loader** uses a control file ending in `.ctl` to match CSV columns to table columns. The SQL scripts then validate and publish the data.

## 6.1 Load the practice survey

1. In **PowerShell** in the project root, run the following single line. It starts SQL*Loader. If a password prompt appears, use the `PRINCE_ADMIN` password. The terminal may hide it.

~~~powershell
sqlldr userid=prince_admin@//localhost:1521/b_20252ima128_prince_lf_db control=data/survey.ctl data=data/survey_demo.csv skip=1 errors=0 log=../lab-results/survey.log
~~~

2. Confirm `322 Rows successfully loaded` or open `lab-results\survey.log` in Notepad and find the loaded row count. `skip=1` skips the header. The practice file includes two rows designed to fail the later SQL cleaning step. SQL*Loader initially stages all 322.
3. If you run the loader again, it replaces the staging table's contents. If you later collect real campus answers, prepare them in the exact column order described in `data/README.md` and use a separate survey deployment without the synthetic responses.

## 6.2 Convert and load your original NPA file

The file includes Chinese agency names. Use an Oracle database with the `AL32UTF8` character set to preserve them. You can check it from SQL*Plus using `SELECT value FROM nls_database_parameters WHERE parameter = 'NLS_CHARACTERSET';`. Ask your lab administrator if the database uses a different setting.

1. Copy `NPA_OP1.csv` from **Downloads** into the `local-data` folder next to the project. The `local-data` folder should be beside `insy8311-capstone-20252ima128`. Open it in Explorer and confirm that the filename ends in `.csv`.
2. In PowerShell from the project root, run:

~~~powershell
Test-Path ..\local-data\NPA_OP1.csv
py .\scripts\prepare_npa_reference.py ..\local-data\NPA_OP1.csv npa_reference.csv
~~~

The first line should show `True`. The second prints a profile and creates `npa_reference.csv` in the project root. The script keeps the source ordinal, top-level agency, and pickup datetime for the reporting import. The original file stays in `local-data`.

3. Run the loader for the prepared file:

~~~powershell
sqlldr userid=prince_admin@//localhost:1521/b_20252ima128_prince_lf_db control=data/npa_reference.ctl data=npa_reference.csv skip=1 errors=0 log=../lab-results/npa.log
~~~

4. Expect **88,835 rows** loaded for the supplied source. If you used a different CSV, check its header against `data/README.md` and use its actual counts.

## 6.3 Clean and publish the data

Start SQL*Plus as `PRINCE_ADMIN` from the **project root**. In Windows PowerShell:

~~~powershell
sqlplus prince_admin@//localhost:1521/b_20252ima128_prince_lf_db
~~~

At `SQL>` run each line and read its output:

~~~sql
SHOW CON_NAME
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
@database/dml/01_staging_load.sql
@database/dml/02_data_cleaning.sql
@database/dml/03_insert_clean_data.sql
@database/dml/05_refresh_npa_reference.sql
EXIT
~~~

| Checkpoint | Expected for the supplied files |
|---|---|
| Survey staging count | 322 rows |
| Survey cleaning | One duplicate and one invalid closed-choice row |
| Stored practice survey | 320 valid synthetic responses |
| NPA reference refresh | 88,835 staged, 88,831 with valid dates, and four excluded for invalid dates |
| NPA summary | 211 agency/month groups. A single record from October 2102 is flagged as a source-date outlier in the report. |

If the count is zero, verify that you loaded the matching control file into the same service name and schema. If the Python adapter says it expected seven NPA columns, confirm you gave it the original `NPA_OP1.csv` and kept the original header.

# 7. Install and try the workflow

**PL/SQL** is Oracle's programming language for stored rules and procedures. Here it decides who can approve claims, which item status can come next, and when an officer can complete a handover. A **package** groups related Oracle procedures and functions.

## 7.1 Install the procedures and functions

In PowerShell at the project root, run:

~~~powershell
Set-Location database
sqlplus prince_admin@//localhost:1521/b_20252ima128_prince_lf_db '@install_workflow.sql'
~~~

Enter the project's database password. The installer reports creation of functions, procedures, and package bodies. When it queries `USER_ERRORS`, expect **no rows selected**. Oracle compiled the code when it installed each module. If it reports an error near a line number, check that section 5 completed and that you are in the project PDB.

At `SQL>`, type `EXIT`. Back at the PowerShell prompt, run `Set-Location ..` to return to the project root.

## 7.2 Add fictional demo reports and verify a handover

Start a new SQL*Plus session as `PRINCE_ADMIN` from the project root. Run the seed once in a fresh project schema, before the security triggers are installed. Then run the tests and dashboard queries.

~~~sql
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
@database/dml/06_seed_demo_operations.sql
@database/tests/07_workflow_tests.sql
@plsql/cursors_and_bulk.sql
@queries/01_window_analytics.sql
SELECT * FROM vw_recovery_outcomes_summary;
~~~

- The seed uses the categories and locations from section 6. It creates fictional reports and role mappings for four demo login names. It prints **Created 36 fictional workflow reports and four demo role mappings**. It refuses to seed a schema that already has actors.
- The workflow test uses temporary rows to check report registration, claim submission, officer approval, competing claims, and handover. It rolls back those test rows at the end.
- The cursor script prints open found items more than 30 days old. The analytics script ranks locations, compares months, and summarizes handovers. Results depend on when you seed and run the database.
- The demo summary should start with **36 total reports**, **18 open**, **9 found awaiting claims**, and **9 verified handovers**. Actual browsing and new records can change these values.

You can keep this SQL*Plus session open for section 8. Use the file `evidence/phase5_workflow.txt` to compare against the original run.

# 8. Test the data rules and compare indexing

In Phase IV you show that Oracle rejects invalid data. In Phase VI you compare the cost of running a search before and after adding an index. An **index** gives Oracle a way to find a small group of records without scanning the whole table. Complete this section before you install the calendar triggers in section 9.

## 8.1 Run the constraint checks

At `SQL>` as `PRINCE_ADMIN`, with SQL*Plus started from the project root:

~~~sql
@database/tests/01_constraint_and_plan_tests.sql
~~~

Expect the intentionally rejected actions below and a final **PASS** message. The script creates and drops a small test table for the duplicate primary key and rolls back the test changes.

| Oracle message | What the test tried |
|---|---|
| `ORA-00001` | Reuse a primary key or a category name |
| `ORA-02291` | Save a report linked to a category that does not exist |
| `ORA-02290` | Use a type or status outside the allowed values |
| `ORA-02292` | Delete a category still linked to an existing report |

## 8.2 Run the same search before and after adding the index

1. In the same SQL*Plus session, create the fictional benchmark rows:

~~~sql
@database/tests/04_benchmark_fixture.sql
~~~

2. Open a **spool** file. Spooling copies the terminal output into a text file. The first run uses the original table without the project search index. In the last line of the output, Oracle prints the database server's `.trc` file path. Save that path for the next subsection. On Linux, use the output location described in the appendix.

~~~sql
SPOOL ../lab-results/tx1_plan.txt
@database/tests/05_benchmark_query.sql TX1_UNINDEXED
SPOOL OFF
~~~

3. Add the indexes and refresh the table statistics that Oracle uses to choose a plan.

~~~sql
@database/ddl/03_indexes.sql
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER,'ITEM_REPORT',cascade=>TRUE)
~~~

4. Run the second search and record its separate trace path:

~~~sql
SPOOL ../lab-results/tx2_plan.txt
@database/tests/05_benchmark_query.sql TX2_INDEXED
SPOOL OFF
~~~

5. Open each plan text file in Notepad. Look at the line for `ITEM_REPORT` in the before file and the line for `IX_REPORT_SEARCH` in the after file. On the verified run the first plan showed **TABLE ACCESS FULL**. The second showed **INDEX RANGE SCAN**. Both runs should return the same number of rows when run against the same fixture.
6. Remove the fictional benchmark rows. Keep the indexes. The 36 demo reports remain available for APEX.

~~~sql
@database/tests/06_remove_benchmark_fixture.sql
EXIT
~~~

If you are only installing the demo and already have benchmark evidence, the minimum schema step is to run `@database/ddl/03_indexes.sql` once from the project root before section 9. The full before-and-after comparison is part of the course evidence.

## 8.3 Convert Oracle trace files into readable reports

Open `tx1_plan.txt` and `tx2_plan.txt`. The last path ending in `.trc` is the one to use. **TKPROF** runs on the Oracle server, where those two files exist. On a local Windows installation, run the following in **PowerShell** from the project root. Replace each quoted path with the matching path you saved. Leave the quotes around it.

~~~powershell
tkprof 'C:\actual\server\path\first_trace.trc' ../lab-results/tx1_tkprof.txt sys=no waits=yes
tkprof 'C:\actual\server\path\second_trace.trc' ../lab-results/tx2_tkprof.txt sys=no waits=yes
~~~

Open the text reports in Notepad. Find the search that refers to `ITEM_REPORT` and filters by category, location, and status. Compare its **query** column for logical reads, **disk** for physical reads, and **elapsed** for running time. Compare the same statement in both files. The verified run recorded **192,000** logical reads before indexing and **4,200** after. Time and reads can differ on another machine. If the trace exists on a school server, ask the administrator to run TKPROF there or give you access to the trace.

# 9. Install the calendar policy and audit

A **trigger** runs automatically when an event occurs. These triggers protect writes on the campus workflow tables and record each security decision. The app uses **Africa/Kigali** time. Weekday writes and writes on dates recorded as holidays are blocked.

1. In PowerShell at the project root, move into the `database` folder and start the installer:

~~~powershell
Set-Location database
sqlplus prince_admin@//localhost:1521/b_20252ima128_prince_lf_db '@install_security.sql'
~~~

2. Enter the project database password. Expect six valid triggers and no entries in `USER_ERRORS`. At `SQL>`, type `EXIT`. In PowerShell run `Set-Location ..`.
3. Start SQL*Plus again as `PRINCE_ADMIN` from the project root and run:

~~~sql
@database/tests/02_security_and_trigger_tests.sql
@database/tests/03_verify_compilation.sql
~~~

4. Find the date-policy lines. The test checks weekdays and a sample holiday in a simulated month, then undoes its sample holiday. It also tests writes against the database's current date. On a weekday, look for **DENIED** and `ORA-20001` on `ITEM_REPORT`, `CLAIM`, and `HANDOVER`.
5. Check the audit output. The attempt records can remain after the application transaction rolls back. This is how you can verify that a blocked attempt was recorded.
6. Re-run `@database/tests/07_workflow_tests.sql` on a non-holiday weekend after the triggers are installed. It should also check the automatic status history. On a weekday, keep using catalog search and the dashboard. Use `evidence/phase6_weekend_replay.txt` to see how an isolated weekend verification looked.

For a real rollout, use the campus's approved holiday list. A database administrator can enter each official date through SQL*Plus as `PRINCE_ADMIN`. For example, the following previews the input form for one entry. Replace both example values with the official holiday date and name before running it.

~~~sql
INSERT INTO holidays (holiday_date, holiday_name)
VALUES (DATE '2030-01-01', 'Example holiday');
COMMIT;
SELECT holiday_date, holiday_name FROM holidays
ORDER BY holiday_date;
~~~

Type `EXIT` when you finish. The rest of the guide returns to the browser after APEX and ORDS are installed.

# 10. Install APEX and start its web server

**APEX** builds the browser pages inside Oracle. **ORDS** connects the browser to that Oracle PDB. Use separate terminal windows so the ORDS web server can keep running while you use SQL*Plus.

## 10.1 Install APEX in the project PDB

1. On Windows open PowerShell. Set `$ApexHome` to the folder that directly contains `apexins.sql`. Check the path and move into it.

~~~powershell
$ApexHome = Join-Path $env:USERPROFILE 'capstone-tools\apex'
Set-Location $ApexHome
Test-Path .\apexins.sql
sqlplus / as sysdba
~~~

2. At `SQL>`, switch to your PDB and check it. Check whether APEX is installed already.

~~~sql
ALTER SESSION SET CONTAINER = b_20252ima128_prince_lf_db;
SHOW CON_NAME
SELECT comp_id, version, status FROM dba_registry
WHERE comp_id IN ('XDB', 'APEX')
ORDER BY comp_id;
~~~

3. If `APEX` already appears as `VALID` at a version that supports the 24.2 export, proceed to the next step for the instance administrator. On a fresh PDB, `XDB` should be `VALID`. If it is invalid, recompile Oracle's components with `@?/rdbms/admin/utlrp.sql`, then rerun the query. As SYSDBA in the project PDB, install APEX:

~~~sql
@apexins.sql SYSAUX SYSAUX TEMP /i/
~~~

This can take several minutes. Wait for **Thank you for installing Oracle APEX** before starting the next action. The APEX distribution folder needs to be writable for installation logs. After the installer finishes, verify `SHOW CON_NAME` again. If the installer exited, start SQL*Plus again from the APEX folder and reselect the project PDB.

4. In SQL*Plus as SYSDBA in the project PDB, set the APEX instance administrator and unlock the web account:

~~~sql
@apxchpwd.sql
ALTER USER APEX_PUBLIC_USER ACCOUNT UNLOCK;
SELECT comp_id, version, status FROM dba_registry
WHERE comp_id IN ('XDB', 'APEX')
ORDER BY comp_id;
EXIT
~~~

When asked for the administrator's username, press **Enter** to keep `ADMIN`. Provide an email address and choose its own password. This is the web administration login. The final query should show **VALID** for the installed Oracle components.

## 10.2 Configure and run ORDS

1. Open a **separate PowerShell window**. Keep this window open while using APEX. Set up the paths and check the ORDS version.

~~~powershell
$Tools = Join-Path $env:USERPROFILE 'capstone-tools'
$ApexHome = Join-Path $Tools 'apex'
$OrdsExe = Join-Path $Tools 'ords\bin\ords.exe'
$OrdsConfig = Join-Path $Tools 'ords-config'
New-Item -ItemType Directory -Force $OrdsConfig
& $OrdsExe --version
~~~

2. For the first setup, run this command as a single line. The prompt asks for the **Oracle SYS password** you set during the Oracle installation. If the tool asks for an additional gateway password, follow the prompt for that named account. Read the final validation message before serving.

~~~powershell
& $OrdsExe --config $OrdsConfig install --admin-user SYS --db-hostname localhost --db-port 1521 --db-servicename b_20252ima128_prince_lf_db --gateway-mode proxied --gateway-user APEX_PUBLIC_USER --password-stdin
~~~

3. Start the server. The `images` folder is inside the extracted APEX distribution.

~~~powershell
& $OrdsExe --config $OrdsConfig serve --port 8181 --apex-images (Join-Path $ApexHome 'images')
~~~

4. Keep the server window open. In Chrome or Edge, open **http://localhost:8181/ords/apex_admin**. You should see the APEX Administration Services sign-in. If another program uses 8181, use a free port such as 8182 in the command and in every following APEX browser address. If the page loads with missing images or no styling, check the `--apex-images` path for the folder that contains the APEX assets.

## 10.3 Connect the project schema to APEX

Open **another** PowerShell window in the **project root**. Run each pair of terminal and SQL*Plus commands in order. Each session uses a different database role.

First start SQL*Plus as the owner of the Oracle instance:

~~~powershell
sqlplus / as sysdba
~~~

At `SQL>` create the limited APEX schema:

~~~sql
@apex/01_runtime_schema.sql
EXIT
~~~

Back in PowerShell, sign in to the project schema:

~~~powershell
sqlplus prince_admin@//localhost:1521/b_20252ima128_prince_lf_db
~~~

At `SQL>` install the APEX API and grant the app its required access:

~~~sql
@apex/02_app_api.sql
@apex/03_runtime_grants.sql
@database/tests/08_apex_privilege_tests.sql
@database/tests/03_verify_compilation.sql
EXIT
~~~

Expect **PASS** from the privilege tests. The app has the access it needs to list categories and locations and run the workflow API.

Back in PowerShell, connect as SYSDBA again:

~~~powershell
sqlplus / as sysdba
~~~

At `SQL>` create the APEX workspace:

~~~sql
@apex/04_workspace.sql
EXIT
~~~

The workspace is called `CAMPUS_LF`. Think of it as the area where you manage the site's pages and users. It uses `LF_APEX` as the parsing schema, the account APEX uses internally to run the application's queries.

# 11. Import the interface and create sign-in accounts

## 11.1 Create the workspace developer

1. In the browser go to **http://localhost:8181/ords/apex_admin**.
2. Sign in as **ADMIN** with the password chosen in `apxchpwd.sql`. Change it if the page prompts you.
3. Choose **Manage Workspaces → Manage Developers and Users** and click **Create User**.
4. Use **LF_BUILDER** as the username, select workspace **CAMPUS_LF**, enter your email address, and select **LF_APEX** as the default schema if the page asks.
5. Make this account a **workspace administrator** and **developer**, enter and confirm a password, then click **Create User** at the bottom. The workspace administrator can later create the application end users.
6. Open **http://localhost:8181/ords/apex**. On its sign-in page fill **Workspace** with `CAMPUS_LF`, **Username** with `LF_BUILDER`, and **Password** with the password you just chose. Click **Sign In**. You should see the workspace home with a tile for **App Builder**.

## 11.2 Import the app from the extracted folder

1. Click **App Builder**. On its home screen, click **Import**.
2. Choose **Select File** or **Choose File**. From the project root open **apex**, select **f128.sql**, then click **Open**. If the page offers a file-type selector, use **Database Application**. Keep the file character set as **Unicode UTF-8**.
3. Click **Next**. If the interface shows **File Import Confirmation**, confirm the file name and click **Next** again.
4. On the **Install Application** screen choose parsing schema **LF_APEX**. For the application ID choose **Reuse Application ID** to keep **128** on a fresh workspace. If 128 is occupied, choose **Auto Assign New Application ID** or enter another free ID and write down the ID displayed after installation.
5. Click **Install Application** and wait for the success message. If APEX offers **Run Application**, you can open it to confirm the login screen appears. Sign in after creating the demo users in the next step.
6. From **App Builder**, open the **Campus Lost and Found** application. Look for pages **Overview**, **Search found items**, **Report an item**, **Submit a claim**, **Officer desk**, and **Source data**. APEX also lists framework pages such as **Global Page** or **Login Page**.

## 11.3 Create the people who will use the app

1. Stay signed in to the **CAMPUS_LF** workspace as **LF_BUILDER**. At the top of the workspace, open the **Administration** menu, typically the person or gear icon. Choose **Manage Users and Groups**. If you first see the Workspace Administration home, choose **Manage Users and Groups** there.
2. Click **Create User**. Enter the first username from the table below. Enter an email if required, choose and confirm a password, and leave the account unlocked. For these four app accounts choose **No** for administrator and developer privileges. If a first-sign-in password change is enabled, follow that prompt when the user first signs in.
3. Click **Create User**. Repeat for each row, using the displayed username exactly. The demo seed in section 7 already created a matching database role entry for each username.

| Username | What to use the account for |
|---|---|
| `DEMO_STUDENT` | Test catalog search, item reporting, and claim submission |
| `DEMO_STAFF` | Test reporting and claiming as staff |
| `DEMO_OFFICER` | Review claims and record handovers |
| `DEMO_SUPERVISOR` | Review operational totals and the policy-denial count |

Keep the passwords somewhere private. The app sign-in uses the account password you create here.

If App Builder already contains a previous deployment, inspect its application ID before selecting **Reuse Application ID**. An import that replaces an existing ID can replace that app's definitions.

# 12. Use the finished app

In your browser open **http://localhost:8181/ords/f?p=128:1**. If your import was assigned another ID, replace **128** with that number. In the app sign-in form, enter one of the demo usernames and its own password. The app's menu appears across the top.

## 12.1 Check the dashboard and search as a student

1. Sign in as **DEMO_STUDENT**. Select **Overview** if it is not already selected. Look for cards named **Open reports**, **Found items awaiting claims**, **Verified handovers**, **Recovery rate**, and **Average turnaround**.
2. Scroll to **Monthly recovery by category**. Find the report month, item category, and number of handovers.
3. Click **Search**. Leave the category and location blank for the first search. Type `demo cards` in **Keyword** and click the blue **Search** button under the form.
4. In the results, read the **Report** number on the left, followed by **Item**, **Category**, **Location**, **Reported**, and **Status**. Try clearing the keyword and selecting a single campus location to see the results change.
5. Click **Source data**. This page displays pickup months and valid notice counts from your original NPA CSV. The original import produced an October 2102 row because its source date could be parsed. It is a known outlier.

![Actual APEX dashboard using the fictional campus workflow. The PDB name appears under the banner.](screenshots/phase5/01_apex_dashboard.png){width=100%}

## 12.2 Make a found-item report and submit a claim

On weekdays, steps that save changes can show **ORA-20001**. This is the calendar policy working. You can verify that denial immediately. To complete the full example, use a Saturday or Sunday that is absent from the holiday table. Reads and searches work throughout the week.

1. As **DEMO_STUDENT**, click **Report item**. Under **Report details**, select **Found** for **Report type**, **Keys** for **Category**, and **Library** for **Campus location**.
2. Enter `Practice key ring near the reading room` in **General item description**. For real use, enter only a general description and share proof privately when asked by an officer.
3. Click **Register report**. On an allowed day expect **The item report was registered.** On a weekday expect a policy denial. To complete the remaining example, the report must first save successfully.
4. Open **Search**, type `Practice key ring`, and click **Search**. Write down its **Report** number. It should show **OPEN**.
5. From the top-right username menu choose **Sign Out**. Sign in to the application as **DEMO_STAFF** to practice the claimant's side.
6. Click **Submit claim**. Enter your report number in **Found report number**, select **Item description** under **Verification method**, and click **Submit claim** beneath the form.
7. Expect **The claim was submitted for review.** The item can now show **MATCHED** when you find it in the catalog. The officer can see a new pending claim with its own claim number.

## 12.3 Approve the claim and verify the handover

1. Sign out from the username menu and sign in as **DEMO_OFFICER**. The menu now shows **Officer desk**. Open it.
2. In **Officer queue**, find the item you just reported. Match its **Report** number and description. Write down the number in the **Claim** column.
3. For this fictional test, scroll to **Record ownership decision**. Enter the **Claim number**, choose **Approve** under **Decision**, and click **Save decision**. Expect **The officer decision was saved.** A competing pending claim can be rejected by the workflow.
4. In **Record verified handover**, enter the same number under **Approved claim number**. The verification code is optional. In a real case, verify the physical handover before using this button. For your classroom test, click **Confirm handover** and look for **The verified handover was recorded.**
5. Open **Overview** and confirm the verified handover count increased. Refresh the browser if the tab was left open before the test.

![Actual APEX officer queue. Scroll down on this page to reach its decision and handover forms.](screenshots/phase5/02_apex_officer_desk.png){width=100%}

# 13. Prepare your evidence and finish the report

Screenshots show what you saw. SQL*Plus logs show the complete Oracle output. Each piece is useful at a different point in the project.

1. Open the window with the result you want to capture. On Windows press **Windows key + Shift + S**, choose rectangle capture, and drag over the result. Click the notification, select **Save as**, and save the image in your `lab-results` folder. Choose names such as `01-pdb-read-write.png` and `02-archive-mode.png`.
2. Include the PDB name in database result screenshots. At `SQL>`, run `SHOW CON_NAME` before the test or query you want to capture. In the APEX app, leave the line that shows the PDB name beneath the page banner visible.
3. To save long Oracle results, use `SPOOL ../lab-results/your-result.txt` before the SQL*Plus commands and `SPOOL OFF` afterward. Windows saves the file beside the project in `lab-results` when you started SQL*Plus from the project root.
4. Open `docs/phase6_report.pdf` for the original eight evaluation answers. If your assignment needs fresh evidence from your own setup, add your actual outputs and explain differences in `docs/phase6_report.md`. Use the figures from your own run when you submit it as your evidence.

| Phase | Useful evidence to collect | Existing example |
|---|---|---|
| I and II | Proposal, presentation, process diagram, and explanation of student and officer actions | `docs/phase1_presentation.pdf` and `docs/phase2_process_model.md` |
| III | PDB **READ WRITE**, archive mode, online tablespaces, and the configured HTTPS port | `screenshots/phase3/` |
| IV | Table relationship diagram, rejected constraint tests, CSV counts, and both execution plans | `docs/design/` and `screenshots/phase4/` |
| V | Compilation, temporary workflow test, and APEX screenshots | `evidence/phase5_workflow.txt` and `screenshots/phase5/` |
| VI | Weekday denial, weekend history, restricted runtime access, and the two TKPROF reports | `evidence/phase6_*.txt` and `trace/` |

Keep your original local copies of the raw CSV, passwords, and ORDS configuration outside the material you share. If you choose to add your own evidence to GitHub, review the screenshots and logs for personal information first.

# 14. Put the project on GitHub

GitHub is where you store and share the source code and evidence. Your installed Oracle database, APEX, and ORDS serve the running app. An address beginning with `localhost` opens on the machine running ORDS. If a live remote demo is required, use the school-provided Oracle server or a hosted Oracle environment and follow its administrator's access instructions.

## 14.1 Create your GitHub repository

1. In the browser open **github.com**, sign in, then click **+ → New repository** near the upper right. [GitHub](https://github.com/)
2. Under **Repository name**, enter `insy8311-capstone-20252ima128`.
3. Pick the visibility required by your course. For a private repository, give your evaluator access through **Settings → Collaborators** if the course asks for it.
4. Start with an empty repository. Leave the remote README, license and gitignore options off, then click **Create repository**. The project folder already has its README and gitignore.
5. On the **Quick setup** screen choose **HTTPS** and copy the repository address. It looks like the example below with your GitHub username in place of `YOUR-USERNAME`.

## 14.2 Send the extracted files

In PowerShell at the project root run `Test-Path .\README.md` again. If it says `True`, follow the commands below. The next commands create a local Git history, add the files, and create the first commit.

~~~powershell
git init -b main
git status --short
git add .
git diff --cached --name-only
~~~

Scan the staged filenames. Your project scripts, diagrams, screenshots and report belong here. The original `NPA_OP1.csv`, credentials, and ORDS configuration stay local. The included `.gitignore` covers the named local data files and common generated logs. If you see a private file staged by mistake, move it outside the project or run `git rm --cached -- filename` to remove only the staged copy.

~~~powershell
git commit -m "Add Campus Lost and Found capstone"
~~~

If Git asks who you are, set the identity for this repository and retry. Replace both example values with information you want attached to your commits. GitHub provides a noreply email address in **Settings → Emails** if you prefer that option.

~~~powershell
git config user.name 'Your Name'
git config user.email 'your-github-email@example.com'
git commit -m "Add Campus Lost and Found capstone"
~~~

Attach your local repository to GitHub. Use the URL you copied from GitHub for the first command:

~~~powershell
git remote add origin https://github.com/YOUR-USERNAME/insy8311-capstone-20252ima128.git
git remote -v
git push -u origin main
~~~

If Git Credential Manager opens a browser window, sign in to the GitHub account that owns the repository and follow its authorization prompt. If Git says `remote origin already exists`, use `git remote -v` to see where it points. If it points to a different repository and you intend to change it, use `git remote set-url origin` followed by the correct repository URL.

After Git reports the push succeeded, refresh the GitHub page. You should see **README.md**, **apex**, **database**, and **docs**. Click **apex → f128.sql** and **docs → phase6_report.pdf** to check the view your evaluator will see. Copy the GitHub repository URL from the address bar for submission.

# 15. Troubleshoot common first-run problems

| What happens | What to check first |
|---|---|
| You see `PS ...>` and SQL keywords fail | Start SQL*Plus. When the prompt changes to `SQL>`, run the SQL or `@` command again. |
| `SQL>` appears when you try `git`, `sqlldr` or `Set-Location` | Use `EXIT` to go back to PowerShell. |
| A terminal tool is unrecognized | Reopen PowerShell after installing it. Use `Get-Command name` or add the tool's actual `bin` folder to this window's `PATH`. |
| `SP2-0310: unable to open file` | Exit SQL*Plus, confirm the file in Explorer, use the indicated working folder, then reopen SQL*Plus there. For the three installer files, start from the `database` folder. |
| `ORA-01017: invalid username/password` | Recheck which account is requested. Use the Oracle setup password for `SYS`, the project password for `PRINCE_ADMIN`, and the password created in the workspace for demo users. |
| `ORA-12541: no listener` | Confirm Oracle is running and the port is correct. Use `Test-NetConnection localhost -Port 1521` on Windows. |
| `ORA-12514` or the PDB is missing | Check the spelling of the PDB service. As SYSDBA in the root, run `SHOW PDBS`. Ask the lab administrator if the PDB needs opening or registration. |
| An installer says an object already exists | A previous attempt may have completed that step. Check the named object and its status first. Avoid running every create statement again over the same project. |
| APEX Administration Services fails to load | Check the ORDS terminal, confirm port 8181 and the PDB service, and verify that APEX is **VALID**. Keep ORDS running while the browser is open. |
| APEX shows the wrong workspace or schema | Sign in to `CAMPUS_LF` with the workspace developer. When importing, choose `LF_APEX`. |
| APEX login works but a student cannot save a report | Check for `ORA-20001` and the current Kigali date. Check that the username matches one of the demo role mappings and that the account is active. |
| An officer button or queue is missing | Sign out and sign back in as `DEMO_OFFICER`. The role mapping checks the signed-in username. |
| GitHub returns `403` | Check the URL from `git remote -v` and sign in as the account with write access to that repository. |
| The browser cannot open EM Express | Check port 5502 and the Oracle deployment's TLS settings. The original run confirmed the configured port and could not complete the browser TLS handshake. Continue with SQL verification and the ORDS app on 8181. |

**Restarting your local demo later.** On Windows, check that OracleServiceXE and the listener service are running. Open PowerShell and repeat the **serve** command in section 10.2 with the same ORDS configuration. In your browser, reopen the APEX URL and sign in. When you finish, press **Ctrl+C** in the ORDS window to stop the web server. Your saved database rows remain on disk.

# Appendix A. Linux setup with Docker {#linux-setup}

This route is for a Linux x86-64 computer with enough free space to run Oracle XE in Docker. The project was verified in a Linux Oracle XE lab. The steps here use a normal Docker installation on your own Linux machine. A Windows reader can stay with the previous sections.

## A.1 Prepare the files and tools on Linux

1. Install Docker Engine for your distribution and complete its user-access setup. Your account needs to be able to run `docker version` successfully. [Docker Engine installation](https://docs.docker.com/engine/install/)
2. Install Python 3, Java 21, Git, and an unzip tool for your distribution. In your terminal run `python3 --version`, `java -version`, `git --version`, and `unzip -v` to check them.
3. Extract the project ZIP. In the terminal change into the folder with `README.md`. Use `pwd` to see the current path and `ls` to check for `README.md`. In the following example the project folder is under `~/campus-lf`.
4. Use the download links in section 2 to download the same APEX 24.2 and ORDS 24.4 ZIPs. Put the extracted APEX directory at `~/capstone-tools/apex` and the extracted ORDS files at `~/capstone-tools/ords`. Verify that the APEX folder contains `apexins.sql` and `images/`, and that ORDS has `bin/ords`.
5. From the project root, create folders next to the project for logs and data.

~~~bash
mkdir -p ../lab-results ../local-data
ls ~/capstone-tools/apex/apexins.sql
ls ~/capstone-tools/ords/bin/ords
~~~

## A.2 Start your Oracle container

Open a Linux terminal in the project root. In this example the container is named `capstone-oracle`. A Docker **volume** preserves the installed database files when the container stops. The two port mappings make the listener and monitoring port available to your own machine.

Enter the initial Oracle password when this block asks. Docker receives it through an environment variable for the local container. Keep the container and password private. After startup, the shell clears the variable.

~~~bash
read -rsp 'Choose an Oracle SYS password: ' ORACLE_PASSWORD
printf '\n'
export ORACLE_PASSWORD
docker run -d --name capstone-oracle --shm-size=1g \
  -e ORACLE_PASSWORD \
  -p 127.0.0.1:1521:1521 -p 127.0.0.1:5502:5502 \
  -v capstone-oradata:/opt/oracle/oradata \
  -v "$PWD:/project:ro" \
  -v "$HOME/capstone-tools/apex:/apex:ro" \
  gvenzl/oracle-xe:21-faststart
unset ORACLE_PASSWORD
docker logs -f capstone-oracle
~~~

If Docker downloads layers, wait until it finishes. Wait in the logs for **DATABASE IS READY TO USE!**. Press **Ctrl+C** to leave the log viewer. The database container keeps running. A later boot can start it again with `docker start capstone-oracle`.

In the terminal open a shell **inside the container**, starting in the mounted project folder:

~~~bash
docker exec -it -w /project capstone-oracle bash
~~~

The prompt now belongs to the container. Create its archive and result folders, then open SQL*Plus:

~~~bash
mkdir -p /opt/oracle/oradata/lfarchive /tmp/lf-results
sqlplus / as sysdba
~~~

At `SQL>`, use the Linux data paths for section 4.2. Set the archive path if you are enabling ARCHIVELOG on the dedicated instance.

~~~sql
ALTER SYSTEM SET db_create_file_dest =
  '/opt/oracle/oradata' SCOPE=BOTH;
ALTER SYSTEM SET log_archive_dest_1 =
  'LOCATION=/opt/oracle/oradata/lfarchive' SCOPE=BOTH;
~~~

Continue with section 4's Oracle commands from the container. The project root is `/project`, and its database directory is `/project/database`. Use `cd /project` or `cd /project/database` at the container shell instead of Windows `Set-Location`. At `SQL>` the SQL and `@` commands are the same.

## A.3 Use the project and result folders in the container

For section 6, prepare the NPA data with Python **on the Linux host**, outside the container. Copy the original file to the host's `../local-data` folder and run this from the host project root:

~~~bash
python3 scripts/prepare_npa_reference.py ../local-data/NPA_OP1.csv npa_reference.csv
~~~

Run the two SQL*Loader commands from section 6 **inside the container**, at its shell prompt in `/project`. Change their log paths to `log=/tmp/lf-results/survey.log` and `log=/tmp/lf-results/npa.log`. The generated CSV on the host appears in the mounted `/project` folder in the container.

For section 8, use `SPOOL /tmp/lf-results/tx1_plan.txt` and `SPOOL /tmp/lf-results/tx2_plan.txt` in the container's SQL*Plus. In the container shell use TKPROF with the actual Linux trace paths returned from those runs, for example:

~~~bash
tkprof '/actual/trace/path/first_trace.trc' /tmp/lf-results/tx1_tkprof.txt sys=no waits=yes
tkprof '/actual/trace/path/second_trace.trc' /tmp/lf-results/tx2_tkprof.txt sys=no waits=yes
~~~

At the container shell, `exit` returns you to the host terminal. From the host project root, copy the saved files out of the container when required:

~~~bash
docker cp capstone-oracle:/tmp/lf-results/. ../lab-results/
~~~

## A.4 Install APEX in the container and run ORDS on the host

The APEX software is mounted read-only in the container at `/apex`. Create a writable working directory for the log files and link it to the distribution. At the container shell, run:

~~~bash
mkdir -p /tmp/capstone-apex
for path in /apex/*; do
  ln -sf "$path" /tmp/capstone-apex/
done
cd /tmp/capstone-apex
sqlplus / as sysdba
~~~

Run the SQL and installer commands from section 10.1 at `SQL>`. After installation, go back to `/project` inside the container when running the project SQL commands from section 10.3.

On the **host**, open a separate Linux terminal to configure and serve ORDS. Here the database listener is reachable at `localhost:1521` through Docker's port mapping. Enter the Oracle SYS password when prompted.

~~~bash
ORDS_BIN="$HOME/capstone-tools/ords/bin/ords"
ORDS_CONF="$HOME/capstone-tools/ords-config"
mkdir -p "$ORDS_CONF"
"$ORDS_BIN" --config "$ORDS_CONF" install \
  --admin-user SYS --db-hostname localhost --db-port 1521 \
  --db-servicename b_20252ima128_prince_lf_db \
  --gateway-mode proxied --gateway-user APEX_PUBLIC_USER \
  --password-stdin
"$ORDS_BIN" --config "$ORDS_CONF" serve --port 8181 \
  --apex-images "$HOME/capstone-tools/apex/images"
~~~

Use your **host browser** for sections 11 and 12. GitHub and Git commands work on the host. Replace the Windows `Test-Path .\README.md` check with `ls README.md`. To take a screenshot, use your desktop's screenshot tool or the **PrtSc** key if available.
