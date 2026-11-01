({
	helperMethod : function() {
		
	},
    fetchAvailableForecastByLength : function(component){
        component.set("v.isForecastSpinner",true);
        console.log('isForecastSpinner',component.get("v.isForecastSpinner"));
		var selectWeek=component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
        var varietyName = component.get("v.varietyName");
        var extraDaysBeforeMonday = component.get("v.extraDaysBeforeMonday");
        var action = component.get('c.getAvailableForecastPerLength');
        action.setParams({
            "deliveryWeek":selectWeek,
            "selectedFarm":selectedFarm,
            "variety":varietyName, 
            "extraDaysBeforeMonday":extraDaysBeforeMonday
        });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            { 
                var rows = response.getReturnValue();
                console.log('Available Forecast');
                console.log(JSON.stringify(rows));
                component.set("v.availableForecastPerLength",rows);
                component.set("v.availableForecastPerLengthRcrds", rows.classifications);
                component.set("v.availableForecastPerLengthHeader", rows.weekDates);
                component.set("v.isForecastSpinner",false);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isForecastSpinner",false);
            }
        }))
        $A.enqueueAction(action);
        
    },
    fetchForecastSummaryRecords: function(component)
    {
        var selectWeek=component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
        var varietyName = component.get("v.varietyName");
        var extraDaysBeforeMonday = component.get("v.extraDaysBeforeMonday");
        console.log(selectedFarm);
        
        console.log(selectWeek)
        var action = component.get('c.getForecastDetailsSummary');
        action.setParams({
            "deliveryWeek":selectWeek,
            "selectedFarm":selectedFarm,
            "variety":varietyName, 
            "extraDaysBeforeMonday":extraDaysBeforeMonday
        });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            { 
                var rows = response.getReturnValue();
                component.set("v.forecastSummaryInfo",rows);
                var records = [];
                if(rows.hasOwnProperty('mapForecastClass'))
                {
                   for(var x in rows['mapForecastClass'])
                   {
                       var obj = {};
                       obj['Classfication'] = x;
                       obj['Records'] = rows['mapForecastClass'][x];
                       obj['total'] = rows['forecastTotals'][x];
                       records.push(obj);
                   }
                   component.set("v.forecastClassificationRecords",records);
                }
                if(rows.hasOwnProperty('forecastSummrybyLength'))
                {
                    component.set("v.forecastSummaryByLength",rows.forecastSummrybyLength)
                }
                this.getForecastSummaryPerFrm(component);
                this.fetchAvailableForecast(component);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isForecastSpinner",false);
            }
        }))
        $A.enqueueAction(action);
    },
    getForecastSummaryPerFrm: function(component){
        let forecastSummaryInfo = component.get("v.forecastSummaryInfo");
        let records = [];
        if(forecastSummaryInfo.hasOwnProperty('forecastSummrybyLength'))
        {
            component.set("v.forecastSummaryByLength",forecastSummaryInfo.forecastSummrybyLength);
            var summary = forecastSummaryInfo.forecastSummrybyLength || [];
            
            for (var i = 0; i < summary.length; i++) {
                var group = summary[i];
                var classification = group.classification;
                
                var details = group.forecstDetails || [];
                for (var j = 0; j < details.length; j++) {
                    var detail = details[j];
                    
                    // Create a shallow copy (no spread operator)
                    var row = {};
                    for (var key in detail) {
                        if (detail.hasOwnProperty(key)) {
                            row[key] = detail[key];
                        }
                    }
                    
                    // Add / normalize classification
                    row.classification = classification || detail.classfication;
                    
                    // Normalize negative numeric values
                    for (var k in row) {
                        if (row.hasOwnProperty(k) && typeof row[k] === 'number') {
                            row[k] = Math.max(0, row[k]);
                        }
                    }
                    
                    // Cleanup typo field
                    if (row.classfication) {
                        delete row.classfication;
                    }
                    
                    records.push(row);
                }
            }
            
            component.set("v.forecastPerFarm", records);
            /*for(var f in forecastSummaryInfo.forecastSummrybyLength){
                if(forecastSummaryInfo.forecastSummrybyLength[f].hasOwnProperty('forecstDetails')){
                    records.push(...forecastSummaryInfo.forecastSummrybyLength[f]['forecstDetails']);
                }
            }
            component.set("v.forecastPerFarm",records);*/
        }
        let weekDates = component.get("v.forecastSummaryInfo.weekDates");
        
        /*new change starts here*/
        let days = [];
        if (weekDates) {
            for (let key in weekDates) {
                if (weekDates.hasOwnProperty(key)) {
                    days.push({ key: key, value: weekDates[key], dateObj: new Date(weekDates[key]) });
                }
            }
            // Sort ascending so earliest date comes first
            days.sort(function(a, b) {
                return a.dateObj - b.dateObj;
            });
            // Remove the temporary dateObj property
            days.forEach(d => delete d.dateObj);
        }
        component.set("v.weekDays", days);
        /*new change ends here*/
            
        component.set("v.isForecastSpinner",false);
        
    },
    fetchForecastSummaryPerFarm: function(component)
    {
        var selectWeek=component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
        var varietyName = component.get("v.varietyName");
        var extraDaysBeforeMonday = component.get("v.extraDaysBeforeMonday");
        console.log(selectedFarm);
        
        console.log(selectWeek)
        var action = component.get('c.getForecastPerFarm');
        action.setParams({"deliveryWeek":selectWeek,"selectedFarm":selectedFarm,"variety":varietyName, "extraDaysBeforeMonday":extraDaysBeforeMonday});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            { 
                var rows = response.getReturnValue();
                component.set("v.forecastPerFarm",rows);
                
                component.set("v.isForecastSpinner",false);
                console.log(rows)
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isForecastSpinner",false);
            }
        }))
        $A.enqueueAction(action);
    },
    fetchConfirmedSummaryOrder : function(component){
        component.set("v.isForecastSpinner",true);
        console.log('isForecastSpinner',component.get("v.isForecastSpinner"));
		var selectWeek=component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
        var varietyName = component.get("v.varietyName");
        var extraDaysBeforeMonday = component.get("v.extraDaysBeforeMonday");
        var action = component.get('c.getConfirmedOrders');
        action.setParams({
            "deliveryWeek":selectWeek,
            "selectedFarm":selectedFarm,
            "variety":varietyName, 
            "extraDaysBeforeMonday":extraDaysBeforeMonday,
            "isLastWeekharvest": component.get("v.isLastWeekharvest")
        });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            { 
                var rows = response.getReturnValue();
                component.set("v.farmConfirmedSummaryOrders",rows);
                component.set("v.farmConfirmedSummary", rows.classifications);
                component.set("v.farmConfirmedSummaryHeader", rows.weekDates);
                this.fetchAvailableForecastByLength(component);
                component.set("v.isForecastSpinner",false);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isForecastSpinner",false);
            }
        }))
        $A.enqueueAction(action);
        
    },
    fetchAvailableForecast : function(component){
        component.set("v.isForecastSpinner",true);
        console.log('isForecastSpinner',component.get("v.isForecastSpinner"));
		var selectWeek=component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
        var varietyName = component.get("v.varietyName");
        var extraDaysBeforeMonday = component.get("v.extraDaysBeforeMonday");
        var action = component.get('c.getAvailableForecast');
        action.setParams({
            "deliveryWeek":selectWeek,
            "selectedFarm":selectedFarm,
            "variety":varietyName, 
            "extraDaysBeforeMonday":extraDaysBeforeMonday
        });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            { 
                var rows = response.getReturnValue();
                component.set("v.farmAvailableForecasts",rows);
                component.set("v.farmAvailableForecastRcrds", rows.classifications);
                component.set("v.farmAvailableForecastHeader", rows.weekDates);
                component.set("v.isForecastSpinner",false);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isForecastSpinner",false);
            }
        }))
        $A.enqueueAction(action);

    },
    fetchWeeklySummary : function(component){
        component.set("v.isForecastSpinner",true);
        var action = component.get('c.getWeeklySummary');
        action.setParams({
            "deliveryWeek":component.get("v.selectWeek"),
            "selectedFarm":component.get("v.selectedFarm"),
            "variety":component.get("v.varietyName")
        });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS")
            {
                component.set("v.weeklySummary", response.getReturnValue());
                component.set("v.isForecastSpinner",false);
            }
            else if (state === "ERROR")
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isForecastSpinner",false);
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
    },
    getDateOfWeek : function(w, y){
        let date = new Date(y, 0, (1 + (w - 1) * 7)); // Elle's method
        date.setDate(date.getDate() + (1 - date.getDay())); // 0 - Sunday, 1 - Monday etc
        if(date.getDay() === new Date().getDay()){
            date.setDate(date.getDate() + (6 - date.getDay()));
            component.set("v.extraDaysBeforeMonday", date.toJSON().slice(0,10));
        }
    },
    downloadConfirmedSummaryCSV : function(component, rows) {
        var csvRows = [];
        // Header
        var header = [
            'Farm',
            'Variety',
            'Classification',
            'Color',
            'Harvest Total',
            'Harvest Daily Average',
            rows.weekDates[0],
            rows.weekDates[1],
            rows.weekDates[2],
            rows.weekDates[3],
            rows.weekDates[4],
            rows.weekDates[5],
            rows.weekDates[6],
            'Total Forecast'
            
        ];
        
        csvRows.push(header.join(','));
        console.log(csvRows)
        // Data
        rows.classifications.forEach(function(classificationWrapper){
            
            (classificationWrapper.forecastDetails || []).forEach(function(rec){
                
                var row = [
                    '"' + (rec.farm || '') + '"',
                    '"' + (rec.flowerName || '') + '"',
                    '"' + (rec.classification || '') + '"',
                    '"' + (rec.color || '') + '"',
                    rec.harvestTotal || 0,
                    rec.harvestDailyAverage || 0,
                    rec.mondayQty || 0,
                    rec.tuesdayQty || 0,
                    rec.wednesdayQty || 0,
                    rec.thursdayQty || 0,
                    rec.fridayQty || 0,
                    rec.saturdayQty || 0,
                    rec.sundayQty || 0,
                    rec.totalForecast || 0
                ];
                
                csvRows.push(row.join(','));
            });
        });
        console.log(csvRows);
        var csvString = csvRows.join('\n');
        var csvString = csvRows.join('\n');
        
        var encodedUri = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csvString);
        
        var link = document.createElement('a');
        link.setAttribute('href', encodedUri);
        link.setAttribute(
            'download',
            'Confirmed_Order_Summary_' + new Date().toISOString().substring(0,10) + '.csv'
        );
        
        document.body.appendChild(link);
        //window.setTimeout(function() {
            link.click();
            document.body.removeChild(link);
        //}, 0);
    },
    downloadAvailableForecastPerVarietyCSV : function(component, rows) {
        var csvRows = [];
        // Header
        var header = [
            'Farm',
            'Variety',
            'Classification',
            'Color',
            'Total Confirmed Orders',
            rows.weekDates[0],
            rows.weekDates[1],
            rows.weekDates[2],
            rows.weekDates[3],
            rows.weekDates[4],
            rows.weekDates[5],
            rows.weekDates[6],
            'Total Forecast'
            
        ];
        
        csvRows.push(header.join(','));
        console.log(csvRows)
        // Data
        rows.classifications.forEach(function(classificationWrapper){
            
            (classificationWrapper.forecastDetails || []).forEach(function(rec){
                
                var row = [
                    '"' + (rec.farm || '') + '"',
                    '"' + (rec.flowerName || '') + '"',
                    '"' + (rec.classification || '') + '"',
                    '"' + (rec.color || '') + '"',
                    rec.totalOrders || 0,
                    rec.mondayQty || 0,
                    rec.tuesdayQty || 0,
                    rec.wednesdayQty || 0,
                    rec.thursdayQty || 0,
                    rec.fridayQty || 0,
                    rec.saturdayQty || 0,
                    rec.sundayQty || 0,
                    rec.totalAvailable || 0
                ];
                
                csvRows.push(row.join(','));
            });
        });
        console.log(csvRows);
        var csvString = csvRows.join('\n');
        var csvString = csvRows.join('\n');
        
        var encodedUri = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csvString);
        
        var link = document.createElement('a');
        link.setAttribute('href', encodedUri);
        link.setAttribute(
            'download',
            'Forecast_Availability_Per_Variety_' + new Date().toISOString().substring(0,10) + '.csv'
        );
        
        document.body.appendChild(link);
        //window.setTimeout(function() {
            link.click();
            document.body.removeChild(link);
        //}, 0);
    },
    downloadAvailableForecastPerLengthCSV : function(component, rows) {
        var csvRows = [];
        // Header
        var header = [
            'Farm',
            'Variety',
            'Classification',
            'Color',
            rows.weekDates[0],
            rows.weekDates[1],
            rows.weekDates[2],
            rows.weekDates[3],
            rows.weekDates[4],
            rows.weekDates[5],
            rows.weekDates[6],
            'Total Forecast'
            
        ];
        
        csvRows.push(header.join(','));
        console.log(csvRows)
        // Data
        rows.classifications.forEach(function(classificationWrapper){
            
            (classificationWrapper.forecastDetails || []).forEach(function(rec){
                
                var row = [
                    '"' + (rec.farm || '') + '"',
                    '"' + (rec.flowerName || '') + '"',
                    '"' + (rec.classification || '') + '"',
                    '"' + (rec.color || '') + '"',
                    rec.mondayQty || 0,
                    rec.tuesdayQty || 0,
                    rec.wednesdayQty || 0,
                    rec.thursdayQty || 0,
                    rec.fridayQty || 0,
                    rec.saturdayQty || 0,
                    rec.sundayQty || 0,
                    rec.totalAvailable || 0
                ];
                
                csvRows.push(row.join(','));
            });
        });
        console.log(csvRows);
        var csvString = csvRows.join('\n');
        var csvString = csvRows.join('\n');
        
        var encodedUri = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csvString);
        
        var link = document.createElement('a');
        link.setAttribute('href', encodedUri);
        link.setAttribute(
            'download',
            'Forecast_Availability_Per_Length_' + new Date().toISOString().substring(0,10) + '.csv'
        );

        document.body.appendChild(link);
        //window.setTimeout(function() {
            link.click();
            document.body.removeChild(link);
        //}, 0);
    },
    downloadWeeklySummaryCSV : function(component, summary) {
        var csvRows = [];
        csvRows.push('Week ' + summary.week);
        csvRows.push([
            'Farm',
            'Variety',
            'Classification',
            'Color',
            'Total Forecast',
            'Harvest Total',
            'Total Orders',
            'Forecast - Harvest',
            'Harvest - Orders',
            'Forecast Accuracy %',
            'Sales %',
            'Unsold %'
        ].join(','));

        summary.rows.forEach(function(rec){
            var row = [
                '"' + (rec.farm || '') + '"',
                '"' + (rec.flowerName || '') + '"',
                '"' + (rec.classification || '') + '"',
                '"' + (rec.color || '') + '"',
                rec.totalForecast || 0,
                rec.harvestTotal || 0,
                rec.totalOrders || 0,
                rec.forecastLessHarvest || 0,
                rec.harvestLessOrders || 0,
                (rec.forecastAccuracy || 0) + '%',
                (rec.salesPercent || 0) + '%',
                (rec.unsoldPercent || 0) + '%'
            ];
            csvRows.push(row.join(','));
        });

        var encodedUri = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csvRows.join('\n'));

        var link = document.createElement('a');
        link.setAttribute('href', encodedUri);
        link.setAttribute(
            'download',
            'Weekly_Summary_Week_' + summary.week + '_' + new Date().toISOString().substring(0,10) + '.csv'
        );

        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    },
    
    
})