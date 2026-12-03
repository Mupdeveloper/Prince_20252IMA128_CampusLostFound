### &#x20;                           **Database Normalization**



&#x20;                                                          



&#x20;                                     



#### &#x20;                           **Unnormalized form (UNF)**



&#x20;                              A single lost-and-found spreadsheet could hold item details, category names, campus

&#x20;                              locations, and several claims in the same row. This would repeat category and

&#x20;                              location details across reports and make it difficult to track multiple claims.



#### &#x20;                         **First normal form (1NF)**



&#x20;                               Each field stores one value. Each report has its own row in `ITEM\_REPORT`, and

&#x20;                                 each claim has its own row in `CLAIM`. A report can have multiple claims, with

&#x20;                                 each claim linked to its report by a foreign key.



#### &#x20;                      **Second normal form (2NF)**



&#x20;                              Reports and claims each have a single-column primary key. Report details depend

&#x20;                              on the report ID, and claim details depend on the claim ID. Since each key has

&#x20;                               one column, there are no partial dependencies on those keys.



#### &#x20;                      **Third normal form (3NF)**



&#x20;                         `ITEM\_REPORT` stores foreign keys to `ITEM\_CATEGORY` and `CAMPUS\_LOCATION`.

&#x20;                         Category names are stored in `ITEM\_CATEGORY`, and location names are stored in

&#x20;                        `CAMPUS\_LOCATION`. This means a category or location name can be updated once

&#x20;                         for all reports that reference it.



&#x20;                       \[Entity-relationship diagram](erd.png) · \[Data dictionary](data\_dictionary.md)

