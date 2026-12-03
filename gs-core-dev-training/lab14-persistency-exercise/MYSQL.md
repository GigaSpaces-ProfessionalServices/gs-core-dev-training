# gs-core-dev-training - lab14-persistency-exercise

## Optional: native MySQL instead of PostgreSQL

Use this page only if you cannot run Docker. It replaces section 2.1 of the [lab README](README.md): install MySQL 8 Community Server natively,
create the database and user, and point the mirror service at MySQL. The MySQL JDBC driver is already included in the BillBuddyPersistency jar.

#### 1 Install MySQL DB (Windows)

1. Go to https://dev.mysql.com/downloads/installer/ and download the MySQL Installer for Windows.
2. Run the installer and choose the **Server only** setup type.  
    Note: *Make sure you shut down any prior existing MySQL servers in your system.*
3. When prompted, set the root password (suggested password `Giga1234$`) and keep the default port 3306.
4. Keep the option to configure MySQL as a Windows service and start it. The server now runs in the background and starts with Windows.
5. Open a command window and add the MySQL client to your path, for example:  
    `set PATH=%PATH%;"C:\Program Files\MySQL\MySQL Server 8.4\bin"`  
    (*adjust the version in the path to the one you installed*)

#### 2 Install MySQL DB (Linux)

1. Install:  
   Ubuntu/Debian: `sudo apt-get install mysql-server`  
   Red Hat/Rocky/Fedora: `sudo dnf install mysql-server`
2. Start the MySQL service:  
   Ubuntu/Debian: `sudo systemctl start mysql`  
   Red Hat/Rocky/Fedora: `sudo systemctl start mysqld`
3. Check that it is running: `systemctl status mysql` (or `mysqld` on Red Hat)

#### 3 Install MySQL DB (Mac)

Use either Homebrew or the MySQL package installer.

* Homebrew:
    1. Run: `brew install mysql`
    2. Run: `brew services start mysql`
* Package installer:
    1. Go to https://dev.mysql.com/downloads/mysql/ and download the macOS DMG Archive for your processor (ARM for Apple silicon, x86 for Intel).
    2. Open the DMG and double-click the package to install it. Set the root password when prompted (suggested password `Giga1234$`).
    3. Start MySQL from **System Settings > MySQL**, or in a terminal run:  
        `sudo /usr/local/mysql/support-files/mysql.server start`  
        Note: *If you wish to stop or restart run the same command with stop or restart at the end.*
    4. Add the client to your path: `export PATH=$PATH:/usr/local/mysql/bin`

#### 4 Database configuration and setup

1. Run the secure installation (sets the root password and removes test users and databases).  
    Skip this if you already set the root password in the installer (Windows, Mac package installer).
```
    mysql_secure_installation
    # Suggested password 'Giga1234$'
    # Linux users: run it with sudo
```
2. Create the database, the user and its privileges
```
       mysql -u root -p
       # Linux (Ubuntu/Debian): if root login with a password fails, use: sudo mysql
       # In mysql session
       CREATE DATABASE jbillbuddy;
       CREATE USER 'jbillbuddy'@'%' IDENTIFIED BY 'Giga1234$';
       GRANT ALL PRIVILEGES ON jbillbuddy.* TO 'jbillbuddy'@'%';

       # Verify
       SELECT user,host FROM mysql.user; SHOW GRANTS for jbillbuddy;
       exit
```
3. Validate that you can login with the new user and that the database is empty:
```
       mysql -u jbillbuddy -p jbillbuddy
       # In mysql session
       show tables;
       # Verify no tables exist ("Empty set")
       exit
```

#### 5 Point the mirror service at MySQL

In BillBuddyPersistency `src/main/resources/META-INF/spring/pu.xml` change these three values, then rebuild with `mvn package`:

| Property | PostgreSQL (default) | MySQL |
|---|---|---|
| `driverClassName` | `org.postgresql.Driver` | `com.mysql.cj.jdbc.Driver` |
| `url` | `jdbc:postgresql://localhost:5432/jbillbuddy` | `jdbc:mysql://localhost:3306/jbillbuddy` |
| `hibernate.dialect` | `org.hibernate.dialect.PostgreSQLDialect` | `org.hibernate.dialect.MySQLDialect` |

Then continue with section 2.2 of the [lab README](README.md). In 2.8, use the MySQL client instead of psql (no quoting needed):
```
    mysql -u jbillbuddy -p jbillbuddy
    show tables;
    select * from Merchant;
```
