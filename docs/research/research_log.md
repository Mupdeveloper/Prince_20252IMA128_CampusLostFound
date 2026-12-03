## &#x20;**Research Log**



### **1.SQL\*Loader login error**



SQL\*Loader rejected the connection string before asking for my password.

&#x20;I set the LOCAL environment variable in PowerShell to point to my project database.

&#x20;Then I ran SQL\*Loader with the username prince\_admin and entered my password when prompted.

&#x20;The import worked.



### **2.Java setup for ORDS**



ORDS could not start because Java was missing on my computer. After the download link failed, I installed Microsoft OpenJDK 21 using winget. I opened a new PowerShell window, checked the installation with `java -version`, and started ORDS using `java -jar`.

### 

### **3.Invalid pickup dates**



I loaded 88,835 found-property notices into Oracle. Four had invalid pickup dates, so I excluded them from the monthly pickup summary. The summary included 88,831 notices.

