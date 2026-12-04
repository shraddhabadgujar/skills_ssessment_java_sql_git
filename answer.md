A1. Linux and Bash 
1. A Java service on a Linux server stopped answering. List the commands you wouldrun in the first 5 minutes and what each tells you. [2]
ps -ef 
top
uptime
application log
free -h
netstat -anpt 
df -h

2. What does set -euo pipefail do at the top of a script, and why is it useful? [1]
set -e 
exit when error occur

set -u
display error for undefined variable

set -o pipefail
it devrives the return of code based on the complete of chain of pipeline commands rather than status of last command from the pipeline chain
for ex. 
$ vi text.sh
!#/bin/bash

cat abc.txt | wc -l
echo "exit code:" $?

output:
exit code: 0

$ vi text.sh
!#/bin/bash
set -o pipefail
cat abc.txt | wc -l
echo "exit code:" $?

Output:
exit code: 1

3.Write one command that shows the 5 largest files under /var/log and its subfolders.[1]
du -h $(find /var/log/ -type f) | sort -rh | head -5

4. A disk is 100% full, but du shows much less used space than df . What is the likely cause and how do you fix it without a reboot? [2]
df -h shows the filesystem level usage. however du shows the disk space consumed by the files or directories
if df -h shows 100% full but du dont then disk is still being utlized by open files which are being used by the applications because even though file is deleted but its disk space is not released until all processes close their references to it. so in this case, we can find out those processes/applications and restart it

--------------------
A2. Java core and multithreading (8)
5. Explain the difference between HashMap, ConcurrentHashMap and Collections.synchronizedMap. When would you use each? [2]
Map stores data in Key-value

HashMap is being used when single thread or process works on map 
ConcurrentHashMap is suitable for concurrent access/operations of map by multiple threads
Collections.synchronizedMap wraps an existing map and synchronizes each operations using a shared lock  

6. What is wrong with this code when many threads call next() ? Give two ways to fix it.[2]
public class Counter 
{ 
	private int value; 
	public int next() 
		{ return value++; }
}

sigle thread execution:
if value = 1:
return 1
and then increment with 1 then it becomes 2

But incase of multiple threads:
value++ can be updated by multiple threads at a time hence increments can be lost due to parallel execution. So we can make the operations in synchronized way so we can use synchronized keyword to the  the method like below

public class Counter 
{ 
	private int value; 
	public synchronized int next() 
		{ return value++; }
}

7. What is the difference between checked and unchecked exceptions? Why is catch(Exception e) {} dangerous in production code?
Checked exceptions: we can declare these exceptions such as IOEXCEPTION, FileNotFoundException 
Unchecked exception: These are runtime exception such as NullPointerException or IllegalArgumentException

catch(Exception e) {}
It is dangerous because we are not handling it like not explicilty mentioning the exception message. If such thing happens then we would not know the cause incase we investigate it thoroughly.

8. Name two design patterns you have used or seen in Java code. For each, give the problem it solved.
I know the concept of design patterns:

MVC (Model-View-Controller)
Let's say user clicks on Subscribe button on GUI (View), in the backend POST API gets called, Controller then validate the request, validate the token and etc and then forwards to Model where actual logic resides. It then process the subscription request,it then create the entry into DB and provide response to Controller and then to user 

Strategy Pattern:
Let's say, during subscription request users can select different packages, such as Daily, Weekly and Monthly.
In the backend, we could implement this functionality using multiple if-else conditions to execute the business logic for each package.
Now, suppose we introduce a new package called Yearly. We would need to modify the existing method and extend the if-else conditions.
As the number of packages increases, maintaining the existing code becomes difficult.

Instead, we can use the Strategy Design Pattern.
First, we define a common SelectPackage interface containing a method such as select()
Then, we create separate classes for Daily, Weekly, Monthly and Yearly packages. Each class implements the SelectPackage interface and provides its own implementation of the select() method
At runtime, based on the package selected by the user, the application chooses the appropriate implementation and executes its business logic
This way, we can introduce new packages by creating new implementation classes without modifying the existing package-selection logic

---------------------
9. You create Executors.newFixedThreadPool(10) and submit tasks that each call a slow external HTTP API with no timeout. What can go wrong under load?

newFixedThreadPool(10) provides only 10 worker threads. 
If all 10 threads are blocked waiting for a slow external HTTP API, new tasks will line up in queue and cannot be executed until a thread becomes available. 
Due to which queue can grow significantly, increasing latency and memory consumption and will cause an outage. 
Instead if configured connection and read timeouts, it will close the connection as per settings so thread can pick the next request.

---------------------
A3. Spring Boot and REST (6)
10. What is dependency injection? Why is constructor injection preferred over fieldinjection (@Autowired on a field)? [1]
11. How do Spring profiles and application-<profile>.properties work? How do you start an app with the local profile? [1]

12. For a REST API, which HTTP status code would you return for: a missing requiredheader, wrong credentials, a resource that does not exist, an unexpected servererror? Why is PUT expected to be idempotent? [2]
a missing requiredheader - 400
wrong credentials - 401
a resource that does not exist - 404
an unexpected servererror - 500
Why is PUT expected to be idempotent? - PUT method updates the existing record, so even though we recall the same PUT method multiple times it should update the record with same value

13. A bean annotated with @ConditionalOnProperty("kafka.enabled.kpi") is not created in production. What do you check?
----------------------
A4. Databases (4)
14. What is an index? Give one case where adding an index makes things worse. [1]
Indexing makes searching operation efficient and quicker 
CREATE INDEX index_name
ON Table_name(column_name);
Indexes consume storage and it makes INSERT, UPDATE and DELETE operations complicated because the database must maintain them. 

15. Name two SQL differences between MySQL and Oracle you would need to handle(syntax, types, paging, sequences…). [1]
Data Types difference:
SQL : DATETIME
ORACLE: DATE or TIMESTAMP

SQL : concat(a,b)
ORACLE: a||b

SQL: VARCHAR(10)
ORACLE: VARCHAR2(10)

Pagination:
SQL uses OFFSET and LIMIT, however in ORACLE we use OFFSET and FETCH ONLY 
SQL
SELECT *
FROM Table_name
ORDER BY pricepoint
LIMIT 10 OFFSET 5

ORACLE:
SELECT * 
FROM Table_name
ORDER BY pricepoint
OFFSET 5 ROWS
FETCH NEXT 10 ROWS ONLY;

16. You must add a NOT NULL column to a table with 50 million rows used by a liveservice. How do you plan the change and its rollback? [2]
Since it is live service, so we cant stop the database for this change. Instead we can follow below approach
Step 1: Alter the table by adding by default NULL column initially  
Step 2: Update the application to insert the record along with new column value
Step 3: Update the value for newly introduced column in historical record (do it in chunks) 
Step 4: Validate all records contain non NULL value for newly added column 
Step 5: Alter the contraints of the column to NOT NULL
Step 6: Monitor

Rollback
Alter the contraints with NULL for the newly added column
Rollback the application version with previous, so newly added column will not be populated  
If newly added column will not require, we can delete the colum 

A5. Git, Maven and CI (5)
17. What is the difference between git merge and git rebase ? When should you not rebase? [1]
git merge - It merges the commits from one branch to another by keeping the commit histories 
git rebase - it replays the commits on top of the another branch and creates new commit IDs 
If you work on shared branch then you should not use rebase because if other developer had already pulled the code from existing commit then it will not match with the new commits

18. You committed to the wrong branch and have not pushed yet. How do you move the commit to the correct branch? [1]
#git log --oneline -5
Search and pick the commit_id 
#git switch expected_branch
#git cherry-pick commit_id
#git switch wrong_branch
#get reset --hard HEAD~1

19. A fix was made on customer branch CUSTOM_SA_MOBILY-2028. How do you get the same fix into master safely? [1]
#git log CUSTOM_SA_MOBILY-2028 --oneline
pick the required commit id 
#git show commit_id
#git switch required_branch
#git cherry-pick commit_id

20. Explain the Maven lifecycle phases compile,test,package,install,deploy. What does mvn -pl core -am install do? [1]
compile: Compiles the main Java source code
test: Runs the project's tests
packages: build the packages like jar/war files
install: install the build artifact into local repository 
deploy: publishes to remote repository 

mvn -pl core -am install
it builds the core and its depends modules and install them on local repository

21. A Jenkins build fails at the Sonar quality gate after your change. What are typical reasons and what do you do? [1]
I am not aware

--------------
A6. Unit testing
I am not aware 

--------------
A7. Messaging — Kafka and ActiveMQ/Artemis
25. What is the difference between a queue and a topic? [1]
Queue (point to point model)- Message which is in queue will be given to a consumer which is available. A message from the queue will be processed only by one consumer 
Topic (publish-subscribe model)- Multiple differenct subscribe receives the copy of one message 
eg. same records can go into charge.edr, associate.edr 

26. In Kafka, what is a consumer group, and what happens when a consumer in the group crashes?
Consumer group means group of consumers that work together to receive message from topic
If one consumer from the group is crashed, then remaining consumers redistibutes the messages 

27. A message keeps failing in a consumer and is retried forever, blocking others. What is a Dead Letter Queue/Topic and how does it help?

--------------
A8. Deployment and servers (2)
28. Describe how you deploy a new WAR/EAR to WildFly or JBoss, and how you roll back if smoke tests fail. [1]
Wildfly deployment can be done using CLI

29. What is the difference between running a service as a Docker container o nKubernetes (with Helm) and as a WAR on WildFly? Name one advantage of each. [1]


----------------
A9. Front-end (1)
30. A form works in Chrome but not in Safari. How do you find the cause? What is CORS and why might an Angular app hit a CORS error calling a REST API? [1]
I will open the developer tool on both browser parallely and check further on network tab, like what is the http header, response, processing time, location block

CORS means Cross origin resource sharing 


-----------------------------------------------------------
Part B3 — SQL

1. For each service, count the subscribers whose toggle is ON

SELECT service_id, COUNT(*) AS subscriber_count
FROM subscriber_toggle
WHERE status = 'ON'
GROUP BY 1;

2. Find subscribers whose toggle for service 60 is OFF but who had a SUCCESSFUL charge for service 60 in the last 24 hours. (This would be a billing bug.)

SELECT DISTINCT msisdn
FROM subscriber_toggle st
JOIN charge_edr cd
ON st.msisdn = ce.msisdn AND st.service_id = ce.service_id
WHERE st.serice_id = 60 AND st.status = 'OFF' AND ce.result= 'SUCCESS'
AND ce.created_at >= NOW() - INTERVAL 24 HOUR AND ce.created_at < NOW();

3. Show the total successful revenue per service per day for the last 7 days, highest revenue first within each day.
SELECT DATE(created_at), service_id, SUM(amount) AS 'Revenue'
FROM charge_edr
WHERE result = 'SUCCESS' 
AND created_at >= NOW() - INTERVAL 7 DAY AND created_at < NOW()
GROUP BY 1,2
ORDER BY 1 ASC,3 DESC,

4. Which index would you add to charge_edr to make queries 2 and 3 fast? Explain inone sentence.
CREATE INDEX index_msisdn_id_result_date
ON charge_edr (msisdn, service_id, result, created_at)

----------------------------------------------------------------
Part B4 — Live issue analysis

maximumPoolSize=10, connectionTimeout=30000
09:30:00.004 INFO [scheduling-1] DailyRevenueReportJob - Starting report for 2026-11-23, parallelism=10 --> 10 tasks can execute parallely
09:30:00.112 INFO [report-exec-1] DailyRevenueReportJob - Querying charge_edr for service batch 1/10
09:30:00.115 INFO [report-exec-2] DailyRevenueReportJob - Querying charge_edr for service batch 2/10 --> batches of 10

09:36:41.870 WARN [http-nio-8080-exec-14] ToggleController - Slow request /toggle/v1/query took 28411 ms --> API call lasted for 28sec
09:40:12.533 ERROR [http-nio-8080-exec-3] ToggleService - Query failed for subscriber 9665****1098 org.springframework.jdbc.CannotGetJdbcConnectionException: Failed to obtain JDBC ConnectionCaused by: java.sql.SQLTransientConnectionException: HikariPool-1 - Connection is not available, request timed out after 30001ms (total=10, active=10, idle=0, waiting=37)
09:40:12.540 ERROR [http-nio-8080-exec-3] GlobalExceptionHandler - Returning 500 INTERNAL_ERROR 
09:51:03.221 INFO [report-exec-4] DailyRevenueReportJob - Batch 4/10 done in 1263 s

1. What is the root cause? Quote the log, thread-dump and DB lines that prove it.
DB connectionPoolSize is defined as 10, and DailyRevenueReportJob has consumed all 10 connections 
09:30:00.004 INFO [scheduling-1] DailyRevenueReportJob - Starting report for 2026-11-23, parallelism=10 --> 10 tasks can execute parallely

The DB query contains the DATE(creted_at) in the where clause, which is not correct due to which it takes time (running for ~21min) instead we should use created_at >= '2026-11-23 00:00:00' AND created_at < '2026-11-24 00:00:00'

This change will give the output quickly so it can release the connection

Once it release the connection, then remaining threads (waiting=37) will get the chance. 
09:40:12.533 ERROR [http-nio-8080-exec-3] ToggleService - Query failed for subscriber 9665****1098 org.springframework.jdbc.CannotGetJdbcConnectionException: Failed to obtain JDBC ConnectionCaused by: java.sql.SQLTransientConnectionException: HikariPool-1 - Connection is not available, request timed out after 30001ms (total=10, active=10, idle=0, waiting=37)

During this situation, the API call which failed with INTERNAL_ERROR would get the connection to process it if we would have used correct where clause in DB query
"http-nio-8080-exec-1..40" TIMED_WAITING (parking) at java.util.concurrent.SynchronousQueue.poll at com.zaxxer.hikari.pool.HikariPool.getConnection(HikariPool.java:181) at ...ToggleRepositoryJdbc.find(ToggleRepositoryJdbc.java:44)

2. What do you do right now to restore service, and what is the risk of each action?
STEP 1: Stop the DailyRevenueReportJob by killing its process
		Risk - Revenue report will contain the partial data
			   If this report is being used by another processes then it will be impacted as well
STEP 2: Delete its respective DB running processes if not killed by STEP 1
		Risk - Revenue report will contain the partial data
			   If by mistakenly we KILL the wrong process then it will have another impact or failure
STEP 3: Monitor the connection pool, thread's state and API response 

3. What permanent fixes would you propose (code, configuration, database)?.
Parallelism for DB queries should be reduced, instead of all 10, we can reduced it to 2-3 depends on the traffic so that remaining available connections can attend the API requests
Update the DB queries with correct WHERE clause such as created_at >= '2026-11-23 00:00:00' AND created_at < '2026-11-24 00:00:00'
We can also add the correct Index to the DB tables such as created_at and service_id
We can also timeout at query execution 

4. Write the reply to L1 in plain language, 4–6 sentences, suitable to forward to the operator.
We observed that revenue reporting related processes were consuming DB connections which impacted the DCB API execution, it didnt get to establish the connection to DB.
For now, we have stopped report execution to handle the API processing. We are currently monitoring the system and planning to improve the query optimization to avoid such incidents in the future.   

5. Which monitoring or alert would have caught this before customers did?
-API response time monitoring - high avg response time should be monitor incase of large number of API calls
-log monitoring which can detect the below log line 
9:40:12.533 ERROR [http-nio-8080-exec-3] ToggleService - Query failed for subscriber 9665****1098 org.springframework.jdbc.CannotGetJdbcConnectionException: Failed to obtain JDBC ConnectionCaused by: java.sql.SQLTransientConnectionException: HikariPool-1 - Connection is not available, request timed out after 30001ms (total=10, active=10, idle=0, waiting=37)
-We can also add alert for long running DB queries 

