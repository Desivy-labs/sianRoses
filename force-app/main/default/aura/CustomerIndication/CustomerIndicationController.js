({
	myAction : function(component, event, helper) {
		
	},
    doInit : function(component,event,helper)
    {
        var currentDate=new Date().toJSON().slice(0,10);
        component.set("v.deliveryDate",currentDate);
         helper.fetchCustomerOrder(component);
        component.set("v.loadingSpinner",true);
    },
    fetchCustomerOrder : function(component, event, helper)
    {
        helper.fetchCustomerOrder(component);
        component.set("v.loadingSpinner",true);
    },
    genereatePDF : function(component, event, helper) {
        var selectedDate = component.get("v.searchDate");
        var selectedFarm = component.get("v.selectedFarm");
		 var genPDF = $A.get("e.force:navigateToURL");
            genPDF.setParams({
              "url": "/apex/StockAvailablitySummaryPDF?searchDate="+selectedDate+'&selectedFarm='+selectedFarm,
              "isredirect": "true"
            });
            genPDF.fire();
	},
    genereateCSV : function(component, event, helper)
    {
         /*var selectedDate = component.get("v.searchDate");
         var selectedFarm = component.get("v.selectedFarm")
        var genCSV = $A.get("e.force:navigateToURL");
        genCSV.setParams({
            "url": "/apex/StockAvailablitySummaryCSV?searchDate="+selectedDate+'&selectedFarm='+selectedFarm,
            "isredirect": "true"
        });
        genCSV.fire();*/
        /*var downloadLink;
        var dataType = 'application/vnd.ms-excel';
        var tableSelect = document.getElementById("tableID");
        var tableHTML = tableSelect.outerHTML.replace(/ /g, '%20');
        var filename = "test";
        // Specify file name
        filename = filename?filename+'.xls':'excel_data.xls';
        
        // Create download link element
        downloadLink = document.createElement("a");
        
        document.body.appendChild(downloadLink);
        
        if(navigator.msSaveOrOpenBlob){
            var blob = new Blob(['\ufeff', tableHTML], {
                type: dataType
            });
            navigator.msSaveOrOpenBlob( blob, filename);
        }else{
            // Create a link to the file
            downloadLink.href = 'data:' + dataType + ', ' + tableHTML;
            
            // Setting the file name
            downloadLink.download = filename;
            
            //triggering the function
            downloadLink.click();
        }*/
        
        
        var rows = document.querySelectorAll('table.customerIndicateTbl tr');
        // Construct csv
        var csv = [];
        for (var i = 0; i < rows.length; i++) {
            var row = [], cols = rows[i].querySelectorAll('td, th');
            for (var j = 0; j < cols.length; j++) {
                // Clean innertext to remove multiple spaces and jumpline (break csv)
                var data = cols[j].innerText.replace(/(\r\n|\n|\r)/gm, '').replace(/(\s\s)/gm, ' ')
                // Escape double-quote with double-double-quote (see https://stackoverflow.com/questions/17808511/properly-escape-a-double-quote-in-csv)
                data = data.replace('/"/g', '""');
                // Push escaped string
                
                row.push('"' + data + '"');
            }
            csv.push(row.join(','));
        }
        var csv_string = csv.join('\n');
        // Download it
        var filename = 'export_tableID_' + new Date().toLocaleDateString() + '.csv';
        var link = document.createElement('a');
        link.style.display = 'none';
        link.setAttribute('target', '_blank');
        link.setAttribute('href', 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv_string));
        link.setAttribute('download', filename);
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
        
    },
})