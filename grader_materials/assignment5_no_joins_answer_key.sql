-- CSCI-UA.0060 - Assignment 5: SQL Queries
-- Alternative answer key without student-written JOIN clauses
--
-- Run the assignment's database setup script before running this file.
-- The supplied views contain joins internally. The remaining cross-table
-- questions use IN, NOT IN, or correlated subqueries.

.headers on
.mode column

-- 1. How many containers of antibiotics are currently available?
SELECT quantityOnHand AS antibioticContainersAvailable
FROM item
WHERE itemDescription = 'bottle of antibiotics';

-- 2. Which volunteers have a phone number that does not start with 2,
--    excluding volunteers whose last name is Jones?
SELECT volunteerName
FROM volunteer
WHERE volunteerTelephone NOT LIKE '2%'
  AND volunteerName NOT LIKE '% Jones';

-- 3. Which volunteers are working on transporting tasks?
-- volunteertask is a view supplied in the database setup script.
SELECT DISTINCT volunteer
FROM volunteertask
WHERE taskType = 'transporting';

-- 4. Which tasks have not been assigned to a volunteer?
SELECT taskDescription
FROM task
WHERE taskCode NOT IN (
    SELECT taskCode
    FROM assignment
);

-- 5. Which package types contain an item whose description includes "bottle"?
SELECT packageTypeName
FROM package_type
WHERE packageTypeId IN (
    SELECT packageTypeId
    FROM package
    WHERE packageId IN (
        SELECT packageId
        FROM package_contents
        WHERE itemId IN (
            SELECT itemId
            FROM item
            WHERE itemDescription LIKE '%bottle%'
        )
    )
);

-- 6. Which items are not in any package?
SELECT itemDescription
FROM item
WHERE itemId NOT IN (
    SELECT itemId
    FROM package_contents
);

-- 7. Which tasks are assigned to volunteers who live in New Jersey?
SELECT DISTINCT taskDescription
FROM task
WHERE taskCode IN (
    SELECT taskCode
    FROM assignment
    WHERE volunteerId IN (
        SELECT volunteerId
        FROM volunteer
        WHERE volunteerAddress LIKE '%NJ%'
    )
);

-- 8. Which volunteers began assignments in the first half of 2021?
SELECT volunteerName
FROM volunteer
WHERE volunteerId IN (
    SELECT volunteerId
    FROM assignment
    WHERE startDateTime >= '2021-01-01'
      AND startDateTime < '2021-07-01'
);

-- 9. Which volunteers were assigned to tasks that packed spam?
SELECT volunteerName
FROM volunteer
WHERE volunteerId IN (
    SELECT volunteerId
    FROM assignment
    WHERE taskCode IN (
        SELECT taskCode
        FROM package
        WHERE packageId IN (
            SELECT packageId
            FROM package_contents
            WHERE itemId IN (
                SELECT itemId
                FROM item
                WHERE itemDescription = 'can of spam'
            )
        )
    )
);

-- 10. Which items have a total value of exactly $100 in one package?
SELECT itemDescription
FROM item
WHERE itemId IN (
    SELECT package_contents.itemId
    FROM package_contents
    WHERE package_contents.itemQuantity * (
        SELECT item.itemValue
        FROM item
        WHERE item.itemId = package_contents.itemId
    ) = 100
);

-- 11. How many distinct volunteers are assigned to tasks with each status?
SELECT task_status.taskStatusName,
       (
           SELECT COUNT(DISTINCT assignment.volunteerId)
           FROM assignment
           WHERE assignment.taskCode IN (
               SELECT task.taskCode
               FROM task
               WHERE task.taskStatusId = task_status.taskStatusId
           )
       ) AS numberOfVolunteers
FROM task_status
ORDER BY numberOfVolunteers DESC, task_status.taskStatusName;

-- 12. Which task creates the heaviest set of packages, and what is its weight?
-- Both requested columns are already in package, so neither a join nor a
-- subquery is needed.
SELECT taskCode,
       SUM(packageWeight) AS totalWeight
FROM package
GROUP BY taskCode
ORDER BY totalWeight DESC
LIMIT 1;

-- 13. How many tasks do not have a type of "packing"?
SELECT COUNT(*) AS numberOfNonPackingTasks
FROM task
WHERE taskTypeId NOT IN (
    SELECT taskTypeId
    FROM task_type
    WHERE taskTypeName = 'packing'
);

-- 14. Of the packed items, which were touched by fewer than 3 volunteers?
SELECT item.itemDescription
FROM item
WHERE item.itemId IN (
    SELECT package_contents.itemId
    FROM package_contents
    GROUP BY package_contents.itemId
    HAVING (
        SELECT COUNT(DISTINCT assignment.volunteerId)
        FROM assignment
        WHERE assignment.taskCode IN (
            SELECT package.taskCode
            FROM package
            WHERE package.packageId IN (
                SELECT matching_contents.packageId
                FROM package_contents AS matching_contents
                WHERE matching_contents.itemId = package_contents.itemId
            )
        )
    ) < 3
);

-- 15. Which packages have a total value greater than $100?
SELECT package_contents.packageId,
       SUM(
           package_contents.itemQuantity * (
               SELECT item.itemValue
               FROM item
               WHERE item.itemId = package_contents.itemId
           )
       ) AS totalValue
FROM package_contents
GROUP BY package_contents.packageId
HAVING totalValue > 100
ORDER BY totalValue ASC;
