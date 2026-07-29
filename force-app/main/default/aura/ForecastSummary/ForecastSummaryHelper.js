({
	helperMethod : function() {
		
	},
    fetchForecastSummaryRecords: function(component)
    {
        var selectWeek=component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
        console.log(selectWeek)
        var action = component.get('c.getForecastSummary');
        action.setParams({"deliveryWeek":selectWeek,"selectedFarm":selectedFarm});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            { 
                var rows = response.getReturnValue();
                component.set("v.forecastSummaryRecords",rows);
                component.set("v.isforecastSpinner",false);
                console.log(rows)
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isforecastSpinner",false);
            }
        }))
        $A.enqueueAction(action);
    },
    getWeekNumber : function(d) {
        // Copy date so don't modify original
        d = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        // Set to nearest Thursday: current date + 4 - current day number
        // Make Sunday's day number 7
        d.setUTCDate(d.getUTCDate() + 4 - (d.getUTCDay()||7));
        // Get first day of year
        var yearStart = new Date(Date.UTC(d.getUTCFullYear(),0,1));
        // Calculate full weeks to nearest Thursday
        var weekNo = Math.ceil(( ( (d - yearStart) / 86400000) + 1)/7);
        // Return array of year and week number
        return weekNo;
    },
    // Returns the ISO week of the date.
    getWeek : function() {
        var date = new Date(this.getTime());
        date.setHours(0, 0, 0, 0);
        // Thursday in current week decides the year.
        date.setDate(date.getDate() + 3 - (date.getDay() + 6) % 7);
        // January 4 is always in week 1.
        var week1 = new Date(date.getFullYear(), 0, 4);
        // Adjust to Thursday in week 1 and count number of weeks from date to week1.
        return 1 + Math.round(((date.getTime() - week1.getTime()) / 86400000 - 3 + (week1.getDay() + 6) % 7) / 7);
    },
    getDateRangeOfWeek:function(weekNo, y){
        var d1, numOfdaysPastSinceLastMonday, rangeIsFrom, rangeIsTo;
        d1 = new Date(''+y+'');
        numOfdaysPastSinceLastMonday = d1.getDay() - 1;
        d1.setDate(d1.getDate() - numOfdaysPastSinceLastMonday);
        d1.setDate(d1.getDate() + (7 * (weekNo - this.getWeekNumber(new Date()))));
        rangeIsFrom = (d1.getMonth() + 1) + "-" + d1.getDate() + "-" + d1.getFullYear();
        d1.setDate(d1.getDate() + 6);
        rangeIsTo = (d1.getMonth() + 1) + "-" + d1.getDate() + "-" + d1.getFullYear() ;
        return rangeIsFrom + " to " + rangeIsTo;
    }
})