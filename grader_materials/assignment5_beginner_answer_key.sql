-- CSCI-UA.0060 - Assignment 5: SQL Queries
-- Beginner answer key for graders
--
-- Run the assignment's database setup script before running this file.
-- These solutions favor clear SQLite syntax over compact or advanced alternatives.

.headers on
.mode column

-- 1. How many containers of antibiotics are currently available?
SELECT quantityOnHand AS antibioticContainersAvailable
FROM item
WHERE itemDescription = 'bottle of antibiotics';

-- 2. Which volunteers have a phone number that does not start with 2,
--    excluding volunteers whose last name is Jones?
-- NULL phone numbers are not included because they are not known phone numbers.
SELECT volunteerName
FROM volunteer
WHERE volunteerTelephone NOT LIKE '2%'
  AND volunteerName NOT LIKE '% Jones';

-- 3. Which volunteers are working on transporting tasks?
SELECT DISTINCT volunteer.volunteerName
FROM volunteer
JOIN assignment
  ON volunteer.volunteerId = assignment.volunteerId
JOIN task
  ON assignment.taskCode = task.taskCode
JOIN task_type
  ON task.taskTypeId = task_type.taskTypeId
WHERE task_type.taskTypeName = 'transporting';

-- 4. Which tasks have not been assigned to a volunteer?
SELECT task.taskDescription
FROM task
LEFT JOIN assignment
  ON task.taskCode = assignment.taskCode
WHERE assignment.volunteerId IS NULL;

-- 5. Which package types contain an item whose description includes "bottle"?
SELECT DISTINCT package_type.packageTypeName
FROM package_type
JOIN package
  ON package_type.packageTypeId = package.packageTypeId
JOIN package_contents
  ON package.packageId = package_contents.packageId
JOIN item
  ON package_contents.itemId = item.itemId
WHERE item.itemDescription LIKE '%bottle%';

-- 6. Which items are not in any package?
SELECT item.itemDescription
FROM item
LEFT JOIN package_contents
  ON item.itemId = package_contents.itemId
WHERE package_contents.packageId IS NULL;

-- 7. Which tasks are assigned to volunteers who live in New Jersey?
-- DISTINCT prevents a task description from appearing more than once when
-- multiple New Jersey volunteers work on the same task.
SELECT DISTINCT task.taskDescription
FROM task
JOIN assignment
  ON task.taskCode = assignment.taskCode
JOIN volunteer
  ON assignment.volunteerId = volunteer.volunteerId
WHERE volunteer.volunteerAddress LIKE '%NJ%';

-- 8. Which volunteers began assignments in the first half of 2021?
-- Using an exclusive July 1 upper boundary works with SQLite text timestamps.
SELECT DISTINCT volunteer.volunteerName
FROM volunteer
JOIN assignment
  ON volunteer.volunteerId = assignment.volunteerId
WHERE assignment.startDateTime >= '2021-01-01'
  AND assignment.startDateTime < '2021-07-01';

-- 9. Which volunteers were assigned to tasks that packed spam?
SELECT DISTINCT volunteer.volunteerName
FROM volunteer
JOIN assignment
  ON volunteer.volunteerId = assignment.volunteerId
JOIN package
  ON assignment.taskCode = package.taskCode
JOIN package_contents
  ON package.packageId = package_contents.packageId
JOIN item
  ON package_contents.itemId = item.itemId
WHERE item.itemDescription = 'can of spam';

-- 10. Which items have a total value of exactly $100 in one package?
SELECT DISTINCT item.itemDescription
FROM item
JOIN package_contents
  ON item.itemId = package_contents.itemId
WHERE item.itemValue * package_contents.itemQuantity = 100;

-- 11. How many volunteers are assigned to tasks with each status?
-- COUNT(DISTINCT ...) counts people, so one person assigned to two tasks with
-- the same status is counted once for that status.
SELECT task_status.taskStatusName,
       COUNT(DISTINCT assignment.volunteerId) AS numberOfVolunteers
FROM task_status
JOIN task
  ON task_status.taskStatusId = task.taskStatusId
JOIN assignment
  ON task.taskCode = assignment.taskCode
GROUP BY task_status.taskStatusId, task_status.taskStatusName
ORDER BY numberOfVolunteers DESC, task_status.taskStatusName;

-- 12. Which task creates the heaviest set of packages, and what is its weight?
-- SQLite permits ORDER BY and LIMIT here, so no subquery is needed.
SELECT task.taskCode,
       SUM(package.packageWeight) AS totalWeight
FROM task
JOIN package
  ON task.taskCode = package.taskCode
GROUP BY task.taskCode
ORDER BY totalWeight DESC
LIMIT 1;

-- 13. How many tasks do not have a type of "packing"?
SELECT COUNT(*) AS numberOfNonPackingTasks
FROM task
JOIN task_type
  ON task.taskTypeId = task_type.taskTypeId
WHERE task_type.taskTypeName <> 'packing';

-- 14. Of the packed items, which were touched by fewer than 3 volunteers?
SELECT item.itemDescription
FROM item
JOIN package_contents
  ON item.itemId = package_contents.itemId
JOIN package
  ON package_contents.packageId = package.packageId
JOIN assignment
  ON package.taskCode = assignment.taskCode
GROUP BY item.itemId, item.itemDescription
HAVING COUNT(DISTINCT assignment.volunteerId) < 3;

-- 15. Which packages have a total value greater than $100?
SELECT package.packageId,
       SUM(item.itemValue * package_contents.itemQuantity) AS totalValue
FROM package
JOIN package_contents
  ON package.packageId = package_contents.packageId
JOIN item
  ON package_contents.itemId = item.itemId
GROUP BY package.packageId
HAVING totalValue > 100
ORDER BY totalValue ASC;
