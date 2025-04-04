# gaslogger
gaslogger is a fuel consumption and cost tracking application. 

## functions
1. users can add fill-ups by filling in their fill up information
2. users can see their fill-up history
3. users are able to edit their vehicle information in the profile page

## before using
1. you must provide your own sheets db api before using. your table must have the following columns: 

```
id	total_price	time	gallon_per_price	gallons	location	fuel_grade	swift_uuid	mileage
```

it doesn't matter which sequence they're in, as long as they are all included, its probably fine. 

2. depending on the distribution of the app, you can either download and use it, or compile as dev. 

## used libraries
1. AlertToast
2. Swift graphs (included in xcode so whatever) 
