### &#x20;**Campus Lost and Found** 



The app helps students search for found items, report lost or found property,

and submit claims. Campus officers can review claims and record verified

handovers. The overview shows campus recovery metrics, and the Source Data

page shows monthly counts from the Taiwanese found-property dataset.



##### ***1.Tools and database***



\- Oracle Database 21c Express Edition

\- Oracle APEX 24.2

\- Oracle REST Data Services (ORDS) 24.4

\- Microsoft OpenJDK 21

\- Project PDB `B\_20252IMA128\_PRINCE\_LF\_DB`

\- APEX workspace `CAMPUS\_LF`, application `128`, parsing schema `LF\_APEX`



The app uses the same Oracle database as the capstone. The `LF\_APEX` schema

calls `PKG\_LF\_APEX` and reads approved lookup views. The database enforces

the write restrictions and records denied operations in the audit log.



##### ***2.Setup***



1\. Set up the project PDB and database objects, then install APEX and configure

&#x20;  ORDS for that PDB.

2\. As SYSDBA, run `apex/01\_runtime\_schema.sql` and `apex/04\_workspace.sql`.

3\. As `PRINCE\_ADMIN`, run `apex/02\_app\_api.sql` and `apex/03\_runtime\_grants.sql`.

4\. In APEX App Builder, import application `128` into `CAMPUS\_LF` and select

&#x20;  `LF\_APEX` as the parsing schema. The app export is \[apex/f128.sql](../apex/f128.sql).



##### ***3.Run the demo***



With ORDS running locally, open `http://127.0.0.1:8181/ords/f?p=128:1`.



\- Sign in as `DEMO\_STUDENT` to open Search. Choose \*\*Cards\*\* and \*\*Administration\*\*,

&#x20; then enter `demo cards` to find the seeded report.

\- Sign in as `DEMO\_OFFICER` to open \*\*Officer desk\*\* and view the pending claims.





#### 4\. **Screenshots**



!\[Student overview with live recovery metrics](screenshots/01\_overview.png)



!\[Search results filtered to Cards and Administration](screenshots/02\_search\_results.png)



!\[Officer desk showing the claims queue](screenshots/03\_officer\_desk.png)

