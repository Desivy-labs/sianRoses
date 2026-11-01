({
	helperMethod : function() {
		
	},
    fetchstockSummaryRecords: function(component)
    {
        var deliveryDate=component.get("v.searchDate");
        var selectedFarm = component.get("v.selectedFarm");
         var varietyName = component.get("v.varietyName");
        var includeHours = component.find('includeHours').get('v.checked');
        console.log(includeHours)
        var action = component.get('c.getStockAvailabilitySummary');
        action.setParams({"deliveryDate":deliveryDate,"selectedFarm":selectedFarm,"variety":varietyName, "includeHours":includeHours});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            { 
                var rows = response.getReturnValue();
                component.set("v.stockSummaryRecords",rows);                
               
                component.set("v.isstockSpinner",false);
                console.log(rows)
                 var shotfallRecords=[];
                  for(var x in rows)
                {
                     
                    console.log(rows[x].remainingStocks);
                    if(rows[x].remainingStocks < 0){
                        console.log('Getting here in a few')
                        console.log(rows[x])
                       shotfallRecords.push(rows[x]);
                       
                    }
                }
                console.log(shotfallRecords);
                component.set("v.shortFall",shotfallRecords);
                this.fetchBalanceSummaryRecords(component);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isstockSpinner",false);
            }
        }))
        $A.enqueueAction(action);
    },
    fetchStocksPerFarm : function(component)
    {
        var deliveryDate=component.get("v.searchDate");
        var selectedFarm = component.get("v.selectedFarm");
         var varietyName = component.get("v.varietyName");
        var farmOption = component.get("v.selectedTab");
        var includeHours = component.find('includeHours').get('v.checked');
        
        console.log(deliveryDate)
        var action = component.get('c.getStocksPerFarm');
        action.setParams({"deliveryDate":deliveryDate,"selectedFarm":selectedFarm,"variety":varietyName, "farmOption":farmOption, "includeHours":includeHours});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            { 
                var rows = response.getReturnValue();
                console.log('stocksPerFarmSummary');
                console.log(JSON.stringify(rows));
                component.set("v.stocksPerFarmSummary",rows);                
               
                component.set("v.isstockSpinner",false);
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isstockSpinner",false);
            }
        }))
        $A.enqueueAction(action);
    },
     fetchstockStockAgeing: function(component)
    {
        var deliveryDate=component.get("v.searchDate");
        var selectedFarm = component.get("v.selectedFarm");
         var varietyName = component.get("v.varietyName");
        var includeHours = component.find('includeHours').get('v.checked');
        console.log(deliveryDate)
        var action = component.get('c.getStockAgeing');
        action.setParams({"deliveryDate":deliveryDate,"selectedFarm":selectedFarm,"variety":varietyName});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            { 
                var rows = response.getReturnValue();
                component.set("v.stockAgeing",rows);
				console.log(rows);                
               
                component.set("v.isstockSpinner",false);
               
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isstockSpinner",false);
            }
        }))
        $A.enqueueAction(action);
    },
    fetchBalanceSummaryRecords: function(component)
    {
        var deliveryDate=component.get("v.searchDate");
        var selectedFarm = component.get("v.selectedFarm");
        var varietyName = component.get("v.varietyName");
        var farmOption = component.get("v.selectedTab");
        var includeHours = component.find('includeHours').get('v.checked');
        console.log(deliveryDate)
        var action = component.get('c.getRemstockAvailabilitySummary');
        action.setParams({"deliveryDate":deliveryDate,"selectedFarm":selectedFarm,"variety":varietyName, 'farmOption':farmOption, "includeHours":includeHours});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            { 
                component.set("v.isstockSpinner",false);
                var rows = response.getReturnValue();
                var records = [];
              
                for(var x in rows)
                {
                    var obj = {};
                    let total = 0;
                    for(var y in rows[x])
                    {
                        obj[y] = rows[x][y];
                        if(y != 'flowerName' && y !='flowerColor')
                        {
                            total += rows[x][y];
                        }    
                    }
                    obj['Total'] = total;
                    var selectedTab = event.getSource().get("v.id");
                    component.set("v.selectedTab",selectedTab);
                    
                    var type = event.getSource().get("v.title");
                    window.selectTabTitle=type;
                    
                    
                     
                             
                    records.push(obj);
                }
                console.log(JSON.stringify(records));
               	component.set("v.remStockSummaryRecords",records);
                	component.set("v.shotfallRecords",shotfallRecords);
                console.log(shotfallRecords)
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.isstockSpinner",false);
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
    downloadCSV : function(table_id, separator) {
		//separator = ','
        // Select rows from table_id
        var rows = document.querySelectorAll('table#' + table_id + ' tr');
        // Construct csv
        var csv = [];
        for (var i = 0; i < rows.length; i++) {
            var row = [], colsHead = rows[i].querySelectorAll('th'), colsBody = rows[i].querySelectorAll('td');
            for (var j = 0; j < colsHead.length; j++) {
                var data = colsHead[j].innerText.replace(/(\r\n|\n|\r)/gm, '').replace(/(\s\s)/gm, ' ');
                //data = data.replace(/"/g, '""');
                row.push('"' + data + '"');
            }
            for (var j = 0; j < colsBody.length; j++) {
                // Clean innertext to remove multiple spaces and jumpline (break csv)
                
                //var data = colsBody[j].innerText.replace(/(\r\n|\n|\r)/gm, '').replace(/(\s\s)/gm, ' ');
                var data = colsBody[j].dataset.stockval.replace(/(\r\n|\n|\r)/gm, '').replace(/(\s\s)/gm, ' ');
                // Escape double-quote with double-double-quote (see https://stackoverflow.com/questions/17808511/properly-escape-a-double-quote-in-csv)
                //const regex = /"/g;
                //data = data.replace(/"/g, '""');
                // Push escaped string
                row.push('"' + data + '"');
            }
            csv.push(row.join(separator));
        }
        var csv_string = csv.join('\n');
        // Download it
        var filename = 'export_' + table_id + '_' + new Date().toLocaleDateString() + '.csv';
        var link = document.createElement('a');
        link.style.display = 'none';
        link.setAttribute('target', '_blank');
        link.setAttribute('href', 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv_string));
        link.setAttribute('download', filename);
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    }
})