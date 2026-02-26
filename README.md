## Data Assumptions

### Lost Reason
1. Lost Reason may change slightly, but Lost_Reason_ID always represents the same lost reason.
2. When Lost Reason changes, the end user wants to see the latest Lost Reason applied to all historical records.
3. New Lost Reason is created by adding a new Lost_Reason_ID.
4. Lost Reason can change; the end user wants to see the latest Lost Reason for the deal.

### Stage
1. Stage name may change slightly, but Stage_ID always represents the same stage.
2. When a stage name changes, the end user wants to see the latest Stage Name applied to all historical records.
3. New Deal Stage is created by adding a new Stage_ID.
4. Deal may have a stage movement in reverse.

### Activity
1. The same activity can be triggered multiple times for the same deal.
2. ‘Done’ field indicates the activity has been conducted/actioned.

### Deal Change
1. Deal Change captures all created Deals. Where changed_field_key is ‘add_time’.

### User
1. User attributes may change over time; end users are only interested in the current user attributes.


## Data Limitations

### Stage
1. Deals are skipping stages, unable to track deal progression accurately. Process change to make stage capture mandatory, recommended.

### Activity_Type
1. ‘Follow Up Call’ activity is no longer active. But there is no record of when it was discontinued. Unable to flag if a matching activity type exists in ‘Activity’, whether this is correct or a data issue.

### Activty
1. ‘Due_to’ is the date the Activity is due by according to Pipedrive API defintion and is not when the activity was conducted. Unable to accurately report when Activity occured.


## Data Issues

### Stage
1. All deals have a lost reason, including deals closed successfully.
~~2. Duplicate rows exist.~~

### Activity
~~1. Duplication exists.~~

### Activity & Stage
1. There are 4571 unique deals in ‘Activity’ source and 1995 unique deals in ‘Deal_Changes’ source. And despite both models looking at the smiliar date range, only 8 deal_id are a match between the two sources.