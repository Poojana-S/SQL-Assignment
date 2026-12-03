# Bank Branch Accounts – Database Normalization

## Denormalized Table (UNF)

The initial table contains customer details, account details, branch details, relationship manager details, balances, and KYC documents. Multiple account values are stored in a single row, separated by commas.

| CustomerID | CustomerName | City | AccountNumbers | AccountTypes | BranchName | ManagerName | Balances | KYCDetails |
|---|---|---|---|---|---|---|---|---|
| 101 | Arun Kumar | Coimbatore | A1001, A1002 | Savings, Current | Gandhipuram | Ravi | 25000, 50000 | PAN, Aadhaar |
| 102 | Priya Sharma | Tiruppur | A1003 | Savings | Peelamedu | Kumar | 15000 | PAN |
| 103 | Karthik Raj | Erode | A1004, A1005 | Current, Savings | Gandhipuram | Ravi | 30000, 20000 | Aadhaar, PAN |
| 104 | Divya S | Coimbatore | A1006 | Savings | RS Puram | Meena | 12000 | PAN |
| 105 | Sanjay Kumar | Salem | A1007, A1008 | Savings, Current | Salem Main | Kumar | 40000, 60000 | PAN, Aadhaar |
| 106 | Meena Devi | Coimbatore | A1009 | Current | Peelamedu | Ravi | 35000 | Aadhaar |
| 107 | Vignesh R | Tiruppur | A1010 | Savings | Gandhipuram | Meena | 18000 | PAN |
| 108 | Nithya K | Erode | A1011, A1012 | Current, Savings | Erode Main | Kumar | 55000, 22000 | Aadhaar, PAN |
| 109 | Prakash M | Salem | A1013 | Savings | Salem Main | Ravi | 28000 | PAN |
| 110 | Anitha R | Coimbatore | A1014, A1015 | Savings, Current | RS Puram | Meena | 32000, 45000 | PAN, Aadhaar |

**Explanation:**

The table is in an unnormalized form because multiple account numbers, account types, balances, and KYC details are stored in single columns. This creates repeating groups and makes data retrieval, insertion, updating, and deletion difficult.

## First Normal Form (1NF)

A table is in First Normal Form when:

- Each column contains atomic (single) values.
- Each record is unique.
- There are no repeating groups or multiple values in a single cell.

The repeating account details are separated into individual rows.

| CustomerID | CustomerName | City | AccountNumber | AccountType | BranchName | ManagerName | Balance | KYCDetails |
|---|---|---|---|---|---|---|---|---|
| 101 | Arun Kumar | Coimbatore | A1001 | Savings | Gandhipuram | Ravi | 25000 | PAN |
| 101 | Arun Kumar | Coimbatore | A1002 | Current | Gandhipuram | Ravi | 50000 | Aadhaar |
| 102 | Priya Sharma | Tiruppur | A1003 | Savings | Peelamedu | Kumar | 15000 | PAN |
| 103 | Karthik Raj | Erode | A1004 | Current | Gandhipuram | Ravi | 30000 | Aadhaar |
| 103 | Karthik Raj | Erode | A1005 | Savings | Gandhipuram | Ravi | 20000 | PAN |
| 104 | Divya S | Coimbatore | A1006 | Savings | RS Puram | Meena | 12000 | PAN |
| 105 | Sanjay Kumar | Salem | A1007 | Savings | Salem Main | Kumar | 40000 | PAN |
| 105 | Sanjay Kumar | Salem | A1008 | Current | Salem Main | Kumar | 60000 | Aadhaar |
| 106 | Meena Devi | Coimbatore | A1009 | Current | Peelamedu | Ravi | 35000 | Aadhaar |
| 107 | Vignesh R | Tiruppur | A1010 | Savings | Gandhipuram | Meena | 18000 | PAN |
| 108 | Nithya K | Erode | A1011 | Current | Erode Main | Kumar | 55000 | Aadhaar |
| 108 | Nithya K | Erode | A1012 | Savings | Erode Main | Kumar | 22000 | PAN |
| 109 | Prakash M | Salem | A1013 | Savings | Salem Main | Ravi | 28000 | PAN |
| 110 | Anitha R | Coimbatore | A1014 | Savings | RS Puram | Meena | 32000 | PAN |
| 110 | Anitha R | Coimbatore | A1015 | Current | RS Puram | Meena | 45000 | Aadhaar |

**Explanation:**

The table is in 1NF because all columns contain atomic values, and each account is represented by a separate row. There are no repeating groups or multiple values in a single cell.

The primary key is AccountNumber because each account number uniquely identifies an account.

## Second Normal Form (2NF)

A table is in Second Normal Form when:

- It is already in First Normal Form.
- It has no partial dependencies.
- Every non-key attribute depends on the whole candidate key.

**Explanation:**

In this dataset, AccountNumber is a single-column candidate key. Therefore, partial dependency cannot occur, and the 1NF table already satisfies 2NF.

If the account table had used a composite key such as (CustomerID, AccountNumber), customer attributes such as CustomerName and City would depend only on CustomerID, not on the entire composite key. Those attributes would need to be moved into a separate Customers table.

For a clearer database design, customer information and account information can be represented separately.

**Customers Table**

| CustomerID (PK) | CustomerName | City |
|---|---|---|
| 101 | Arun Kumar | Coimbatore |
| 102 | Priya Sharma | Tiruppur |
| 103 | Karthik Raj | Erode |
| 104 | Divya S | Coimbatore |
| 105 | Sanjay Kumar | Salem |
| 106 | Meena Devi | Coimbatore |
| 107 | Vignesh R | Tiruppur |
| 108 | Nithya K | Erode |
| 109 | Prakash M | Salem |
| 110 | Anitha R | Coimbatore |

**Accounts Table**

| AccountNumber (PK) | CustomerID (FK) | AccountType | BranchName | ManagerName | Balance |
|---|---|---|---|---|---|
| A1001 | 101 | Savings | Gandhipuram | Ravi | 25000 |
| A1002 | 101 | Current | Gandhipuram | Ravi | 50000 |
| A1003 | 102 | Savings | Peelamedu | Kumar | 15000 |
| A1004 | 103 | Current | Gandhipuram | Ravi | 30000 |
| A1005 | 103 | Savings | Gandhipuram | Ravi | 20000 |
| A1006 | 104 | Savings | RS Puram | Meena | 12000 |
| A1007 | 105 | Savings | Salem Main | Kumar | 40000 |
| A1008 | 105 | Current | Salem Main | Kumar | 60000 |
| A1009 | 106 | Current | Peelamedu | Ravi | 35000 |
| A1010 | 107 | Savings | Gandhipuram | Meena | 18000 |
| A1011 | 108 | Current | Erode Main | Kumar | 55000 |
| A1012 | 108 | Savings | Erode Main | Kumar | 22000 |
| A1013 | 109 | Savings | Salem Main | Ravi | 28000 |
| A1014 | 110 | Savings | RS Puram | Meena | 32000 |
| A1015 | 110 | Current | RS Puram | Meena | 45000 |

## Third Normal Form (3NF)

A table is in Third Normal Form when:

- It is already in Second Normal Form.
- It has no transitive dependencies.
- Non-key attributes depend only on the primary key.

**Explanation:**

In the 2NF design, attributes such as BranchName and ManagerName describe branch and manager information rather than the account itself. AccountType also represents a separate category.

To eliminate these transitive dependencies, the database is divided into separate tables.

**Customers Table**

| CustomerID (PK) | CustomerName | City |
|---|---|---|
| 101 | Arun Kumar | Coimbatore |
| 102 | Priya Sharma | Tiruppur |
| 103 | Karthik Raj | Erode |
| 104 | Divya S | Coimbatore |
| 105 | Sanjay Kumar | Salem |
| 106 | Meena Devi | Coimbatore |
| 107 | Vignesh R | Tiruppur |
| 108 | Nithya K | Erode |
| 109 | Prakash M | Salem |
| 110 | Anitha R | Coimbatore |

**Accounts Table**

| AccountID (PK) | AccountNumber | CustomerID (FK) | AccountTypeID (FK) | BranchID (FK) | Balance |
|---|---|---|---|---|---|
| 1 | A1001 | 101 | AT01 | B01 | 25000 |
| 2 | A1002 | 101 | AT02 | B01 | 50000 |
| 3 | A1003 | 102 | AT01 | B02 | 15000 |
| 4 | A1004 | 103 | AT02 | B01 | 30000 |
| 5 | A1005 | 103 | AT01 | B01 | 20000 |
| 6 | A1006 | 104 | AT01 | B03 | 12000 |
| 7 | A1007 | 105 | AT01 | B04 | 40000 |
| 8 | A1008 | 105 | AT02 | B04 | 60000 |
| 9 | A1009 | 106 | AT02 | B02 | 35000 |
| 10 | A1010 | 107 | AT01 | B01 | 18000 |
| 11 | A1011 | 108 | AT02 | B05 | 55000 |
| 12 | A1012 | 108 | AT01 | B05 | 22000 |
| 13 | A1013 | 109 | AT01 | B04 | 28000 |
| 14 | A1014 | 110 | AT01 | B03 | 32000 |
| 15 | A1015 | 110 | AT02 | B03 | 45000 |

**Branches Table**

| BranchID (PK) | BranchName | City | ManagerID (FK) |
|---|---|---|---|
| B01 | Gandhipuram | Coimbatore | M01 |
| B02 | Peelamedu | Coimbatore | M02 |
| B03 | RS Puram | Coimbatore | M03 |
| B04 | Salem Main | Salem | M02 |
| B05 | Erode Main | Erode | M02 |

**RelationshipManagers Table**

| ManagerID (PK) | ManagerName |
|---|---|
| M01 | Ravi |
| M02 | Kumar |
| M03 | Meena |

**AccountTypes Table**

| AccountTypeID (PK) | AccountType |
|---|---|
| AT01 | Savings |
| AT02 | Current |

**KYCDetails Table**

| KYCID (PK) | CustomerID (FK) | KYCData |
|---|---|---|
| KYC01 | 101 | PAN, Aadhaar |
| KYC02 | 102 | PAN |
| KYC03 | 103 | Aadhaar, PAN |
| KYC04 | 104 | PAN |
| KYC05 | 105 | PAN, Aadhaar |
| KYC06 | 106 | Aadhaar |
| KYC07 | 107 | PAN |
| KYC08 | 108 | Aadhaar, PAN |
| KYC09 | 109 | PAN |
| KYC10 | 110 | PAN, Aadhaar |

KYCData represents the customer's KYC document collection. In an implementation, it can be stored as JSON or normalized into individual KYC document rows.

## Boyce-Codd Normal Form (BCNF)

A table is in Boyce-Codd Normal Form when:

- It is already in Third Normal Form.
- For every non-trivial functional dependency X → Y, X must be a superkey.
- Every determinant must be a candidate key or superkey.

**Explanation:**

The 3NF tables are checked for functional dependencies. Each determinant must uniquely identify a row in its respective table.

The tables satisfy BCNF under the following assumptions:

**Customers Table**

- CustomerID → CustomerName, City
- CustomerID is the primary key.

**Accounts Table**

- AccountID → AccountNumber, CustomerID, AccountTypeID, BranchID, Balance
- AccountNumber is also unique.
- AccountID and AccountNumber are candidate keys.

**Branches Table**

- BranchID → BranchName, City, ManagerID
- BranchID is the primary key.

**RelationshipManagers Table**

- ManagerID → ManagerName
- ManagerID is the primary key.

**AccountTypes Table**

- AccountTypeID → AccountType
- AccountTypeID is the primary key.

**KYCDetails Table**

- KYCID → CustomerID, KYCData
- KYCID is the primary key.
- Each customer has one KYC record in this design.

All non-trivial functional dependencies have a determinant that is a candidate key or superkey. Therefore, the tables satisfy BCNF under these assumptions.

**Conclusion:**

The bank branch account database is progressively organized from an unnormalized table into 1NF, 2NF, 3NF, and BCNF. This reduces data redundancy, avoids insertion, update, and deletion anomalies, and improves data consistency and database structure.