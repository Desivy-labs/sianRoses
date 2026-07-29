({
    doint: function(component,event, helper)
    {
        var today = new Date();
        var nextMonth =new Date();
        component.set('v.fromdate', today.getFullYear() + "-" + (today.getMonth() + 1) + "-" + today.getDate());
        component.set('v.todate', nextMonth.getFullYear() + "-" + (nextMonth.getMonth() + 2) + "-" + nextMonth.getDate());
       
        helper.fetchFarmList(component);
        
    },
 	init: function (cmp, event, helper) 
    {
        //helper.getOrderProduct(cmp);
        helper.getFarms(cmp); 
     },
    onctiveStockPerFarm : function(component,event, helper){
        //helper.fetchStocksPerFarm(component);
    },
    onctiveFetchProduct : function(component,event, helper)
    {
         helper.getExistingProducts(component,event);
        component.set("v.loadingSpinner",true)
    },
    onactiveGetOrder :function(component,event, helper)
    {
         helper.getOrder(component,event);
    },
    closeModel: function(component, event, helper) {
        component.set("v.openStockIn",false);
    },
    closeForecastModel: function(component, event, helper) {
        component.set("v.openForecast",false);
    },
    fetchCurrentStockInColdRoom : function(component, event, helper)
    {
         var orderproduct=event.getSource().get("v.name");
        console.log(orderproduct);
        var inventoryId = orderproduct.Inventory__c;
        component.set("v.openStockIn",true);
        component.set("v.openStockSpinner",true);
        helper.fetchCurrentStockInColdRoom(component,inventoryId,orderproduct.Product__c);
    },
    fetchCurrentStockInForecast : function(component, event, helper)
    {
         var orderproduct=event.getSource().get("v.name");
        console.log(orderproduct);
        var deliveryDate= component.get("v.customerDetails.Delivery_Date__c");
        console.log(deliveryDate);
        var inventoryId = orderproduct.Forecast_Inventory__c;
        var farm = orderproduct.Farm__c;
        console.log(farm)
        component.set("v.openForecast",true);
        component.set("v.openForecastSpinner",true);
        helper.fetchCurrentStockInForecast(component,inventoryId,deliveryDate);
    },
    changeTabVariety : function(component,event,helper)
    {
        
        var variety = event.getSource().get("v.title");
        var oppProdId=event.getSource().get("v.class");
        var prodCount=component.get("v.totalProdCount");
        var prodList=component.get("v.productlist");
        //var total = prodList.length * 3
        var ordprod=component.get("v.orderproductList");
        var total=0;
        var boxes = 0;
        for(var p in ordprod)
        {
            if(ordprod[p]['OrderProd'].Boxes__c!=null)
            {
                boxes += ordprod[p]['OrderProd'].Boxes__c;
            }
            if(ordprod[p]['OrderProd'].Quantity__c!=null)
            {
                total += ordprod[p]['OrderProd'].Quantity__c;
            }
        }
        component.set("v.allocatedQuantity", total);
        component.set("v.allocatedBoxes", boxes);
        component.set("v.currentChildTab",oppProdId)

        var type=component.get("v.customerDetails.Type__c");
        helper.getOrderProductWrapper(component,event.getSource().get("v.class"));
    },
    previuosChildTab : function(component,event,helper)
    {
        var selectOppProd = component.get("v.currentChildTab");
        var listsize=component.get("v.productlist");
        var indx;
        var previousTab='';
        for(var x=0; x<listsize.length; x++)
        {
            if(selectOppProd==listsize[x].Opportunity_Product_Id__c)
            {
                indx=x-1;
                if(indx<listsize.length)
                {
                    previousTab = listsize[indx>0 ?indx:0].Opportunity_Product_Id__c   
                }
            }
        }
        if(previousTab!='')
        {
            component.set("v.childtabId",previousTab)
        }
    },
    nextChildTab : function(component,event,helper)
    {
        var selectOppProd = component.get("v.currentChildTab");
        var listsize=component.get("v.productlist");
        var indx;
        var nextTab='';
        for(var x=0; x<listsize.length; x++)
        {
            
            if(selectOppProd==listsize[x].Opportunity_Product_Id__c)
            {
                indx=x+1;
                if(indx<listsize.length)
                {
                    nextTab = listsize[indx].Opportunity_Product_Id__c   
                }
                else
                {
                     var splittedOrders=component.find("splitted");
                    $A.util.removeClass(splittedOrders, 'hide-order');
                    component.set("v.tabId", "splittedOrder");
                    helper.getSplittedOrderProd(component);
                }
            }
        }
        
        var allValid = component.find('quantityId')
        var errVal = false;
        if(allValid!=null)
        {
            for(var x=0; x<allValid.length; x++)
            {
                if(allValid[x].get("v.errors")!=null)
                {
                    if(typeof allValid[x].get("v.errors")[0] != 'undefined')
                    {
                        if(typeof allValid[x].get("v.errors")[0] == 'object')
                        {
                            errVal = true;
                        }
                    }
                }
            }
        }
        if (errVal) {
            
        } 
        else 
        {
            if(nextTab!='')
            {
                component.set("v.childtabId",nextTab)
            }
        }
        
        
    },
    addQuantity : function(component,event,helper)
    {
        var styleUp = event.getSource();
        component.set("v.allocatedQuantity", null);
        var recordDetails = event.getSource().get("v.labelClass");
        console.log(JSON.stringify(recordDetails));
        var prod=recordDetails.Opportunity_Product_Id__c;
        
        var val=event.getSource().get("v.value");
        var qty=component.get("v.quantity");
        var ordprod=component.get("v.orderproductList");
        var total=0;
        for(var p in ordprod)
        {
            if(ordprod[p]['OrderProd'].Quantity__c!=null)
            {
                total += ordprod[p]['OrderProd'].Quantity__c;
            }
        }
        component.set("v.allocatedQuantity", total);
        if(total==0)
        {
            $A.util.removeClass(styleUp, 'input-style-warning');
            $A.util.removeClass(styleUp, 'input-style-danger');
            $A.util.removeClass(styleUp, 'input-style-success');
           
        }
        else if(total<=qty[0][prod] && total>0)
        {
            $A.util.removeClass(styleUp, 'input-style-warning');
            $A.util.removeClass(styleUp, 'input-style-danger');
            $A.util.addClass(styleUp, 'input-style-success');
        }
        if(total>qty[0][prod])
        {
            $A.util.removeClass(styleUp, 'input-style-warning');
            $A.util.removeClass(styleUp, 'input-style-success');
            $A.util.addClass(styleUp, 'input-style-danger');
            event.getSource().set("v.errors", [{message:"Quantity is beyound the requested " + qty[0][prod]}]);
        }
        else
        {
            event.getSource().set("v.errors", null);
        }
       
        
    },
    addBoxes : function(component,event,helper)
    {
        console.log('11111');
        var styleUp = event.getSource();
        var prod=event.getSource().get("v.labelClass");
        var val=event.getSource().get("v.value");
        var boxes=component.get("v.farmboxes");
        var ordprod=component.get("v.orderproductList");
        console.log('22222');
       
       	 /*setTimeout(function(){
         
            var total=0;
           	var elements =document.getElementsByClassName("testclass");
            console.log(elements.length)
            for(var i=0; i<elements.length; i++)
            {
                console.log(document.getElementsByClassName("testclass"))
                total += parseInt(document.getElementsByClassName("testclass")[i].value);
                
            }
            console.log('TOTAL  -- '+total);
            */
            var total=0;
            for(var p in ordprod)
            {
                if(ordprod[p]['OrderProd'].Boxes__c!=null)
                {
                    total += ordprod[p]['OrderProd'].Boxes__c;
                }
            }
            
            component.set("v.allocatedBoxes", total);
            if(total==0)
            {
                console.log('TOTAL is zero  --');

                $A.util.removeClass(styleUp, 'input-style-warning');
                $A.util.removeClass(styleUp, 'input-style-danger');
                $A.util.removeClass(styleUp, 'input-style-success');
                
            }
            if(total<=boxes[0][prod] && total>0)
            {
                                console.log('TOTAL is okay  --');

                $A.util.addClass(styleUp, 'input-style-success');
                $A.util.removeClass(styleUp, 'input-style-warning');
                $A.util.removeClass(styleUp, 'input-style-danger');
            }
            if(total>boxes[0][prod])
            {
                                console.log('TOTAL more than required  --');

                $A.util.removeClass(styleUp, 'input-style-warning');
                $A.util.removeClass(styleUp, 'input-style-success');
                $A.util.addClass(styleUp, 'input-style-danger');
                event.getSource().set("v.errors", [{message:"Boxes are beyound the requested " + boxes[0][prod]}]);
            }
            else
            {
                event.getSource().set("v.errors", null);
            }
        //}, 1500);
    },
    handleOrderEvent : function(component,event,helper)
    {
        var message = event.getParam("OrderInfo");
         component.set("v.customerDetails", message);
    },
    freightAgentLookupEvent : function(component,event,helper)
    {
        var evnt = event.getParam("objectDetails");
        event.setParam("objectDetails", evnt);
        if(component.get("v.customerDetails")!=null)
        {
            component.set("v.customerDetails.Freight_Agent__c",evnt.Id);
        }
    },
    accountLookupEvent : function(component,event,helper)
    {
        var evnt = event.getParam("searchString");
         
        if(component.get("v.customerDetails")!=null)
        {
            component.set("v.customerDetails.Account__c",evnt.Id);
        }
    },
    createOrderProd: function(component,event,helper)
    {
         var allValid = component.find('quantityId')
        var errVal = false;
        if(allValid!=null)
        {
            for(var x=0; x<allValid.length; x++)
            {
                if(allValid[x].get("v.errors")!=null)
                {
                    if(typeof allValid[x].get("v.errors")[0] != 'undefined')
                    {
                        if(typeof allValid[x].get("v.errors")[0] == 'object')
                        {
                            errVal = true;
                        }
                    }
                }
            }
        }
        if (errVal) {
            
        } 
        else 
        {
           helper.createOrderProduct(component);
           component.set("v.orderCreationSpinner",true);
        }
        
    },
    updateOrderProd : function(component,event,helper)
    {
        var allValid = component.find('quantityId')
        var errVal = false;
        if(allValid!=null)
        {
            for(var x=0; x<allValid.length; x++)
            {
                if(allValid[x].get("v.errors")!=null)
                {
                    if(typeof allValid[x].get("v.errors")[0] != 'undefined')
                    {
                        if(typeof allValid[x].get("v.errors")[0] == 'object')
                        {
                            errVal = true;
                        }
                    }
                }
            }
        }
        if (errVal) {
            
        } else {
            helper.updateOrderProduct(component,event); 
            component.set("v.orderCreationSpinner",true);
        }
    },
    UpdateOrder: function(component,event,helper)
    {
       helper.UpdateOrder(component,'order');      
    },
    cancelOrderCreation: function(component,event,helper)
    {
       var action=confirm("Do you Really want to close the page?");
        var recordId=component.get("v.recordId");
        var OpportunityId=component.get("v.OpportunityId");
        if(action)
        {
            if(recordId!=null)
            {
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": recordId,
                    "slideDevName": "detail"
                });
                navEvt.fire();
            }
            else
            {
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": OpportunityId,
                    "slideDevName": "detail"
                });
                navEvt.fire();
                
            }
        }
        
    },
    goToOrder : function(component,event,helper)
    {
        var orderId=component.get("v.order_Id");
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": orderId,
            "slideDevName": "detail"
        });
        navEvt.fire();
    },
    previousSplittedOrders: function(component,event,helper)
    {
        component.set("v.tabId", "splittedOrder");
    },
    previousOrders: function(component,event,helper)
    {
        component.set("v.tabId", "Orderd");
    },
    previousOrderSplit: function(component,event,helper)
    {
        component.set("v.tabId", "orderSplit");
    },
    nextOrderSplit: function(component,event,helper)
    {
        var ordersplit=component.find("ordersplit");
        $A.util.removeClass(ordersplit, 'slds-hide');
        component.set("v.tabId", "orderSplit");
        component.set('v.OrderType',component.get('v.customerDetails.Type__c'));
        component.set('v.orderPerFarmSpinner',true);
        helper.getOrder(component,event)
        helper.getOriginalOrder(component);
         
      
    },
    nextSplittedOrders: function(component,event,helper)
    {
        var splittedOrders=component.find("splitted");
        $A.util.removeClass(splittedOrders, 'hide-order');
        component.set("v.tabId", "splittedOrder");
        helper.getSplittedOrderProd(component);
    },
    
    
    nextSchedule : function(component,event,helper)
    {
        var schedule=component.find("schedule");
        $A.util.removeClass(schedule, 'hide-order');
        component.set("v.tabId", "orderSchedule");
        
        helper.fetchSchedule(component);
    },
    handleChange: function(cmp) 
    {
        //Display content on the Item Three tab
        var selected = cmp.get("v.tabId");
        cmp.find("tabs").set("v.selectedTabId", selected);
    },

    getSelectedName: function (cmp, event) {
       var selectedRows = event.getParam('selectedRows');
        // Display that fieldName of the selected rows
        for (var i = 0; i < selectedRows.length; i++){
            alert("You selected: " + selectedRows[i].opportunityName);
       	}
    },
    
    //Order schedule action
    fequencyChange: function(component, event, helper)
    {
          
        var frequency=event.getSource();
        var frqncy=frequency.get("v.text");
        if(frqncy!=null)
        {
           if(frqncy=="Daily")
            {
                component.set("v.frequency","Daily");
            }
            if(frqncy=="Weekly")
            {
                component.set("v.frequency","Weekly");
            }
            if(frqncy=="Monthly")
            {
                component.set("v.frequency","Monthly");
               
            } 
        }
      
        
    },
    frequencyDailyChange: function(component, event, helper)
    {
        var frequencyDaily=event.getSource();
        var frqncyDaily=frequencyDaily.get("v.text");
         if(frqncyDaily!=null)
        {
           if(frqncyDaily=="Every Weekday")
            {
                component.set("v.frequency_daily",frqncyDaily);
            }
            if(frqncyDaily=="Every day")
            {
                component.set("v.frequency_daily",frqncyDaily);
            }
            if(frqncyDaily=="Any Day")
            {
              component.set("v.frequency_daily",frqncyDaily); 
            } 
        }
        
        
    },
    frequencyWeeklyChange: function(component, event, helper)
    {
        var frequencyWeekly=event.getSource();
        var frqncyWk=frequencyWeekly.get("v.text");
        component.set("v.frequency_weekly",frqncyWk);
    },
    frequencyMonthlyChange: function(component, event, helper)
    {
        var frequencyMonthly=event.getSource();
        var frqncyMth=frequencyMonthly.get("v.text");
        component.set("v.frequency_monthly",frqncyMth);
        
    },
    saveSchedule: function(component, event, helper)
    {
        var frequency=component.get("v.frequency");
        var fromdate=new Date(component.get("v.fromdate"));
        var fromDay=fromdate.getDate();
        var fromMonth=fromdate.getMonth()+1;
        var fromYear=fromdate.getFullYear();
        var todate=new Date(component.get("v.todate"));
        var toDay=todate.getDate();
        var toMonth=todate.getMonth()+1;
        var toYear=todate.getFullYear();
        var preferredHour = component.get("v.preferredTime")
        var Day_of_month =fromDay==toDay ? fromDay : fromDay +"-"+toDay;
        var Month=fromMonth==toMonth ? fromMonth : fromMonth +"-"+toMonth
        var Day_of_week ="MON-FRI";
        var year= fromYear==toYear ? fromYear : fromYear +"-"+toYear;
        var frequencyDaily;
        var frequencyWeekly;
        var frequencyMonthly;
        var monthlyonday;
        //Dialy frequency
        var frqcyOpt;
        var frq=component.find("frequency");
        for(var f=0; f<frq.length; f++)
        {
            if(frq[f].get("v.text")=="Daily")
            {
                frequencyDaily = component.get("v.frequency_daily");
            }
            else if(frq[f].get("v.text")=="Weekly")
            {
                frequencyWeekly = component.get("v.frequency_weekly");
            }
            else if(frq[f].get("v.text")=="Monthly")
            {
                 frequencyMonthly = component.get("v.frequency_monthly");
        		 monthlyonday = component.get("v.monthlyonday");
            }
        }
        if(frequency == 'Daily' && frequencyDaily=='Every Weekday')
        {
            var schedule= "0 0 0 ? "+Month+" "+Day_of_week+" "+year; 
            component.set("v.customerDetails.Frequency_Option__c",frequencyDaily);
            frqcyOpt=frequencyDaily
            component.set("v.schedule",schedule);
        }
        else if(frequency == 'Daily' && frequencyDaily=='Every day')
        {
            var schedule= "0 0 0 * "+Month+" * "+year; 
            component.set("v.schedule",schedule);
            component.set("v.customerDetails.Frequency_Option__c",frequencyDaily);
            frqcyOpt=frequencyDaily
        }
        else if(frequency == 'Daily' && frequencyDaily=='Any Day')
        {
            var anyDay=component.find("specific_day");
            var weekday = '';
            for(var x=0; x<anyDay.length; x++ )
            {
				if(anyDay[x].get("v.value"))
                {
                    weekday +=anyDay[x].get("v.text")+',';
                }                    
            }
           var schedule= "0 0 0 ? "+Month+" "+weekday.slice(0, -1)+" "+year; 
            frqcyOpt=frequencyDaily
            component.set("v.schedule",schedule);
            component.set("v.customerDetails.Frequency_Option__c",frequencyDaily);
            //var checkCmp = component.find("sunday");
            //console.log(checkCmp.get("v.value"));
        }
        //Weekly frequency
        if(frequency == 'Weekly')
        {
            var schedule= "0 0 0 ? "+Month+" "+frequencyWeekly+" "+year; 
            component.set("v.schedule",schedule);
        }
        //Monthly frequency
        if(frequency == 'Monthly' && frequencyMonthly=='On day')
        {
            var schedule= "0 0 0 "+monthlyonday+" "+Month+" ? "+year; 
            component.set("v.schedule",schedule);
            component.set("v.customerDetails.Frequency_Option__c",frequencyMonthly);
            frqcyOpt=frequencyMonthly;
        }
        else if(frequency == 'Monthly' && frequencyMonthly=='On Week')
        {
           
            component.set("v.customerDetails.Frequency_Option__c",frequencyMonthly);
            frqcyOpt=frequencyMonthly;
            var monthlyweek = component.get("v.monthlyweek");
            var monthlyweekday = component.get("v.monthlyweekday");
            var schedule= "0 0 0 ? "+Month+" "+monthlyweekday+"#"+monthlyweek+" "+year; 
            component.set("v.schedule",schedule);
        }
        var scheduleInsert=component.get("v.schedule");
        var recordId=component.get("v.recordId");
        if(scheduleInsert!=null)
        {	
             component.set("v.customerDetails.Schedule__c",scheduleInsert);
             //component.set("v.customerDetails.Id",recordId);
             component.set("v.customerDetails.Frequency__c",component.get("v.frequency"));
             var  tdate = new Date(component.get("v.todate"));
             component.set("v.customerDetails.Schedule_End_Date__c",tdate);
             var  fdate = new Date(component.get("v.fromdate"));
             component.set("v.customerDetails.Schedule_Start_Date__c",fdate);
             component.set("v.orderScheduleSpinner",true);
             helper.UpdateOrder(component,'schedule')
        }
        
    },
    //File Upload
    handleUploadFinished : function(component, event, helper)
    {
	    var uploadedFiles = event.getParam("files");
        component.set("v.documentId",uploadedFiles[0].documentId);
	},
    calculateWidth : function(component, event, helper) {
        var childObj = event.target
        var parObj = childObj.parentNode;
        var count = 1;
        while(parObj.tagName != 'TH') {
            parObj = parObj.parentNode;
            count++;
        }
        console.log('final tag Name'+parObj.tagName);
        var mouseStart=event.clientX;
        component.set("v.mouseStart",mouseStart);
        component.set("v.oldWidth",parObj.offsetWidth);
    },
    setNewWidth : function(component, event, helper) {
        var childObj = event.target
        var parObj = childObj.parentNode;
        var count = 1;
        while(parObj.tagName != 'TH') {
            parObj = parObj.parentNode;
            count++;
        }
        var mouseStart = component.get("v.mouseStart");
        var oldWidth = component.get("v.oldWidth");
        var newWidth = event.clientX- parseFloat(mouseStart)+parseFloat(oldWidth);
        parObj.style.width = newWidth+'px';
    },
    selectProductRecord : function(component, event, helper)
    {
        console.log(navigator.clipboard)
        
        var data = window.clipboardData.getData('Text');
        console.log(data)
    },
    exportTableToCSV : function(component, event, helper) {
        var csv = [];
        var rows = document.querySelectorAll("table#productDetails tr");
        
        for (var i = 0; i < rows.length; i++) {
            var row = [], cols = rows[i].querySelectorAll("td, th");
            
            for (var j = 0; j < cols.length; j++) 
                row.push(cols[j].innerText);
            
            csv.push(row.join(","));        
        }
        
        // Download CSV file
        helper.downloadCSV(csv.join("\n"), 'Product_Template.csv');
    },
    download_table_as_csv: function(table_id) {
        // Select rows from table_id
        var rows = document.querySelectorAll('table#productDetails tr');
        // Construct csv
        var csv = [];
        for (var i = 0; i < rows.length; i++) {
            var row = [], cols = rows[i].querySelectorAll('td, th');
            for (var j = 0; j < cols.length; j++) {
                // Clean innertext to remove multiple spaces and jumpline (break csv)
                var data = cols[j].innerText.replace(/(\r\n|\n|\r)/gm, '').replace(/(\s\s)/gm, ' ')
                // Escape double-quote with double-double-quote (see https://stackoverflow.com/questions/17808511/properly-escape-a-double-quote-in-csv)
               // data = data.replace(/"/g, '""');
                // Push escaped string
                row.push('"' + data + '"');
            }
            csv.push(row.join(';'));
        }
        var csv_string = csv.join('\n');
        // Download it
        var filename = 'export_ProductTemplate_' + new Date().toLocaleDateString() + '.csv';
        var link = document.createElement('a');
        link.style.display = 'none';
        link.setAttribute('target', '_blank');
        link.setAttribute('href', 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv_string));
        link.setAttribute('download', filename);
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    },
    processData : function(component, event, helper) 
    {
        component.set("v.loadingSpinner",true);
        var allText = component.get("v.readCSVData");
        if(allText)
        {
            var allTextLines = allText.split(/\r\n|\n/);
            var headers = allTextLines[0].split('\t');
            var lines = [];
            var farmArray = [];
            for (var i = 1; i < allTextLines.length; i++) {
                var data = allTextLines[i].split('\t');
                if (data.length == headers.length) 
                {
                    var tarr = [];
                     var prodObj = {};
                    for (var j = 0; j < headers.length; j++) 
                    {
                        prodObj['FarmName'] = data[0] ? data[0].trim(): null;
                        farmArray.push(data[0].trim());
                        prodObj['Name'] = data[1] ? data[1].trim() : null;
                        prodObj['Bunching'] = data[2] ? data[2].trim():null;
                        prodObj['PackRate'] = data[3] ? data[3].trim():null;
                        prodObj['Boxes'] = data[4] ? data[4].trim() :null;
                        prodObj['TotalStems'] = data[5] ? data[5].replace(",","") : null;
                        prodObj['SalesPrices'] = data[6] ? data[6].trim() : null;
                        prodObj['BoxType'] = data[7] ? data[7] : null;
                        prodObj['FlowerFood'] = data[8] ? data[8] : null;
                        prodObj['SleeveType'] = data[9] ? data[9] : null;
                        prodObj['Tags'] = data[10] ? data[10] : null;
                        prodObj['LineDescription'] = data[11];
                        
                       
                        tarr.push(data[j]);
                    }
                     lines.push(prodObj);
                }
            }
            console.log(lines);
            var uniqueArray = Array.from(new Set(farmArray));
            console.log(uniqueArray)
            component.set("v.farmOptionList",uniqueArray);
            helper.getlookupDetails(component, event,lines)
            //component.set("v.productRecord",lines);
            
        }
    },
    
    populateDefaultProduct : function(component,event,helper)
    {
        let products = component.get("v.productRecord");
        let productArray = [];
        let prodObj = {};
        products.push(prodObj);
        component.set("v.productRecord",products);
    },
    handleProductEvent: function(component,event,helper)
    {
        var productRecords = component.get("v.productRecord");
        var product = event.getParam("searchString");
        var recordIndex = event.getParam("recordIndex");
        console.log(JSON.stringify(product))
        
        if(product.hasOwnProperty('Flower_Variety__c')){
            component.set("v.orderRequestProduct", product.Flower_Variety__c);
        }
		if(product.hasOwnProperty('cleared'))
        {
			 for(var x in productRecords)
             {
                 if(x == recordIndex)
                 {
                     if(product['Family'].includes("ROSES"))
                     {
                         delete productRecords[x]['Name'];
                         delete productRecords[x]['ProductId'];
                         delete productRecords[x]['FarmVarietyId'];
                         delete productRecords[x]['FlowerId']; 
                     }
                     if(product['Family'].includes("Boxes Roses"))
                     {
                         delete productRecords[x]['BoxType'];
                         delete productRecords[x]['BoxTypeId'];
                         delete productRecords[x]['ProductBoxTypeId'];   
                     }
                     if(product['Family'].includes("Flower Food"))
                     {
                         delete productRecords[x]['FlowerFood'];
                         delete productRecords[x]['FlowerFoodId'];
                         delete productRecords[x]['ProductFlowerFoodId'];
                     }
                     if(product['Family'].includes("Sleeves"))
                     {
                         delete productRecords[x]['SleeveType'];
                         delete productRecords[x]['SleeveTypeId'];
                         delete productRecords[x]['ProductSleeveTypeId'];
                     }
                     if(product['Family'].includes("Tag"))
                     {
                         delete productRecords[x]['Tag'];
                         delete productRecords[x]['TagId'];
                         delete productRecords[x]['ProductTagId'];
                     }
                 }
             }
        }
        else
        {
            for(var x in productRecords)
            {
                if(x == recordIndex)
                {
                    console.log(x)
                    if(product.hasOwnProperty('Product__c'))
                    {
                        if(product.hasOwnProperty('Product__r'))
                        {
                            if(product['Product__r']['Type__c'].includes("ROSES") || product['Product__r']['Type__c'].includes("SUMMER FLOWERS"))
                            {
                               
                                productRecords[x]['Name'] = product['Name'];
                                productRecords[x]['ProductId'] = product['Product__c'];
                                productRecords[x]['FarmVarietyId'] = product['Id'];
                                productRecords[x]['FlowerId'] = product['Flower_Variety__c']; 
                            }
                            if(product['Product__r']['Family'].includes("Boxes Roses"))
                            {
                                if(product['Name'])
                                {
                                    productRecords[x]['BoxType'] = product['Name'];
                                    productRecords[x]['BoxTypeId'] = product['Flower_Variety__c'];
                                    productRecords[x]['ProductBoxTypeId'] = product['Product__c'];   
                                }
                            }
                            if(product['Product__r']['Family'].includes("Flower Food"))
                            {
                                if(product['Name'])
                                {
                                    productRecords[x]['FlowerFood'] = product['Name'];
                                    productRecords[x]['FlowerFoodId'] = product['Flower_Variety__c'];  
                                    productRecords[x]['ProductFlowerFoodId'] = product['Product__c'];
                                }
                            }
                            if(product['Product__r']['Family'].includes("Sleeves"))
                            {
                                if(product['Name'])
                                {
                                    productRecords[x]['SleeveType'] = product['Name'];
                                    productRecords[x]['SleeveTypeId'] = product['Flower_Variety__c']; 
                                    productRecords[x]['ProductSleeveTypeId'] = product['Product__c'];
                                }
                            }
                            if(product['Product__r']['Family'].includes("Tag"))
                            {
                                if(product['Name'])
                                {
                                    productRecords[x]['Tags'] = product['Name'];
                                    productRecords[x]['TagId'] = product['Flower_Variety__c'];  
                                    productRecords[x]['ProductTagId'] = product['Product__c'];
                                }
                            }
                        }
                    }
                }
            }
            component.set("v.productRecord",productRecords); 
        }
        
        component.set("v.loadingSpinner",false);
    },
    MoveToOrder : function(component,event,helper)
    {
        component.set("v.tabId","Orderd");
        helper.createOppProdOrdrProd(component);
    },
    movetoProduct :  function(component,event,helper)
    {
        component.set("v.tabId","addProducts");
    },
    submitProducts : function(component,event,helper)
    {
        component.set("v.loadingSpinner",true);
        helper.createOppProdOrdrProd(component);
    },
    deleteProductRow : function(component,event,helper)
    {
        var index = event.getSource().get("v.class");
        console.log(index)
        var productRecords = component.get("v.productRecord");
        productRecords.splice(index, 1)
        component.set("v.productRecord",productRecords);
    },
    selectPriceBook : function(component,event,helper)
    {
        var selectedPrcbk = event.getSource().get("v.value");
        var opportunityRecord = component.get("v.opportunityRecord");
        console.log(JSON.stringify(opportunityRecord));
        if(opportunityRecord.hasOwnProperty('Pricebook2Id'))
        {
            if(!opportunityRecord.Pricebook2Id)
            {
                opportunityRecord.Pricebook2Id = selectedPrcbk;
                component.set("v.opportunityRecord",opportunityRecord);
            }
        }
        
    },
    handleFilesChange : function(component,event,helper)
    {
        var files = component.get("v.fileToBeUploaded");
        if (files && files.length > 0) {
            var file = files[0][0];
            var reader = new FileReader();
            reader.onloadend = function() 
            {
                var dataURL = reader.result;
                var content = dataURL.match(/,(.*)$/)[1];
                var records = helper.decodeBase64(content).split(/\r\n|\n/);
                var productRecords = [];
                for(var x in records)
                {
                    if(x>0)
                    {
                        if(records[x].split(",")[0].length>0)
                        {
                            var prodObj = {};
                            prodObj['FarmName'] = records[x].split(",")[0].trim();
                            prodObj['Name'] = records[x].split(",")[1].trim();
                            prodObj['Bunching'] = records[x].split(",")[2].trim() ? records[x].split(",")[2].trim():null ;
                            prodObj['PackRate'] = records[x].split(",")[3].trim() ? records[x].split(",")[3].trim():null ;
                            prodObj['Boxes'] = records[x].split(",")[4].trim() ? records[x].split(",")[4].trim() : null;
                            prodObj['TotalStems'] = records[x].split(",")[5].trim() ? records[x].split(",")[5] : null;
                            prodObj['SalesPrices'] = records[x].split(",")[6].trim() ? records[x].split(",")[6] : null;
                            prodObj['BoxType'] = records[x].split(",")[7];
                            prodObj['FlowerFood'] = records[x].split(",")[8];
                            prodObj['SleeveType'] = records[x].split(",")[9];
                            prodObj['Tags'] = records[x].split(",")[10];
                            prodObj['LineDescription'] = records[x].split(",")[11];
                            prodObj['Truck'] = records[x].split(",")[11];
                            productRecords.push(prodObj);
                            console.log(JSON.stringify(prodObj))
                        }
                    }
                }
                helper.getlookupDetails(component, event,productRecords);
                //component.set("v.productRecord",productRecords);
               
            }
            reader.readAsDataURL(file);
        }
        else{
            helper.hide(component,event);
        }
    },
    handleSelectionChange : function(component,event,helper)
    {
		var values = event.getParam("values");
		console.log(values)        
    },
    checkboxSelect : function(component,event,helper){
       var selectedHeaderCheck = event.getSource().get("v.checked");
        var getAllId = component.find("stockPerFarmcheckbox");
        let orderRequest = component.get('v.orderRequestDetails');
        let orderRequests = component.get("v.orderRequests");
        let orderRequestArray = [];
        if(getAllId){
            if(! Array.isArray(getAllId)){
                component.find("stockPerFarmcheckbox").set("v.checked", selectedHeaderCheck);
            }else{ 
                let varieties = [];
                for (var i = 0; i < getAllId.length; i++) {
                    getAllId[i].set("v.checked", selectedHeaderCheck);
                    if(getAllId[i].get("v.checked")){
                       varieties.push(JSON.parse(JSON.stringify(getAllId[i].get("v.name"))));
                    }
                }
                orderRequests.forEach((stock, index)=> {
                    let varietyIndex = varieties.findIndex(x => JSON.stringify(x) === JSON.stringify(stock));
                    if(JSON.stringify(stock) === JSON.stringify(varieties[varietyIndex]) && varietyIndex === index){
                        orderRequest.push(stock);
                    }
                })
                if(orderRequest.length > 0){
                    component.set('v.orderRequestDetails', orderRequest);
                    component.set("v.orderRequests",orderRequestArray);
                }
            }  
        }
    },
    stockPerFarmBoxSelected : function(component,event,helper){
        let orderRequest = component.get('v.orderRequestDetails');
        let selectedOrderRequest = event.getSource().get("v.name");
        let orderRequests = component.get("v.orderRequests");
        orderRequest.push(selectedOrderRequest);
        component.set('v.orderRequestDetails', orderRequest);
        orderRequests.forEach((stock, index)=> {
            if(JSON.stringify(stock) === JSON.stringify(selectedOrderRequest)){
            	orderRequests.splice(index, 1)
        	}
        })
        component.set("v.orderRequests",orderRequests);
    },
    searchStockPerFarm : function(component,event,helper){
        component.set("v.loadingSpinner", true);
        let stockPerFarmBoxPark = component.find("stockPerFarmBoxPark");
        if(stockPerFarmBoxPark){
            stockPerFarmBoxPark.set("v.checked", false);
        }
        helper.fetchStocksPerFarm(component);
    },
    deleteStockPerFarm : function(component,event,helper){
        let selectedOrderRequest = event.getSource().get("v.name");
        let orderRequests = component.get("v.orderRequestDetails");
        orderRequests.forEach((stock, index)=> {
            if(JSON.stringify(stock) === JSON.stringify(selectedOrderRequest)){
            	orderRequests.splice(index, 1)
        	}
        })
        component.set("v.orderRequestDetails",orderRequests);
    },
    orderRequestDownload: function(component, event, helper){
        let orderRequests = component.get('v.orderRequestDetails');
        let orderRequestDetails = [];
        orderRequests.forEach(ordRequest => {
            let ordRequestObj = {};
         	ordRequestObj['farmName'] = null;
            ordRequestObj['produtName'] = null;  
            ordRequestObj['Bunching'] = null;
            ordRequestObj['coldRmStocks'] = null;
            ordRequestObj['forecastStocks'] = null;
            ordRequestObj['PackRate'] = null;
            ordRequestObj['Boxes'] = null;
            ordRequestObj['TotalStems'] = null;
            ordRequestObj['SalesPrices'] = null;
            const orderedOrdRequest = Object.assign(ordRequestObj, ordRequest);
        	orderRequestDetails.push(orderedOrdRequest);
        });
    	console.log(orderRequestDetails);
    	let orderRequestArray = [];
    	orderRequestDetails.forEach(ordRequest => {
    		let ordRequestObj = {};
 			for(var x in ordRequest){
    			switch(x) {
                    case 'farmName': {
                         ordRequestObj['FARM NAME'] = ordRequest[x]
                    	break;
                    }
                    case 'produtName':{
                        ordRequestObj['PRODUCT VARIETY'] = ordRequest[x];
                    	break;
                    }
                    case 'Bunching':{
                        ordRequestObj['BUNCHING'] = ordRequest[x];
                    	break;
                    }
                    case 'coldRmStocks':{
                        //ordRequestObj['AVAILABLE STOCKS'] = ordRequest[x];
                        break;
                    }
                    case 'forecastStocks':{
                        //ordRequestObj['FORECAST STOCKS'] = ordRequest[x];
                        break;
                    }
                    case 'PackRate':{
                        ordRequestObj['PACK RATE'] = ordRequest[x];
                        break;
                    }
                    case 'Boxes':{
                        ordRequestObj['BOXES'] = ordRequest[x];
                        break;
                    }
                    case 'TotalStems':{
                        ordRequestObj['TOTAL STEMS'] = ordRequest[x];
                    	break;
                    }
                    case 'SalesPrices':{
                        ordRequestObj['SALES PRICE'] = ordRequest[x];
                        break;
                     }
                }
			}
			orderRequestArray.push(ordRequestObj);
		})
        console.log(orderRequestArray);
        helper.convertJsontoCSV(component,orderRequestArray,'Order_Request-Template.csv');
    },
  	orderRequestDetailDownload: function(component, event, helper){
        let orderRequests = component.get('v.orderRequestDetails');
        let orderRequestDetails = [];
        orderRequests.forEach(ordRequest => {
            let ordRequestObj = {};
         	ordRequestObj['farmName'] = null;
            ordRequestObj['produtName'] = null;  
            ordRequestObj['Bunching'] = null;
            ordRequestObj['coldRmStocks'] = null;
            ordRequestObj['forecastStocks'] = null;
            ordRequestObj['PackRate'] = null;
            ordRequestObj['Boxes'] = null;
            ordRequestObj['TotalStems'] = null;
            ordRequestObj['SalesPrices'] = null;
            const orderedOrdRequest = Object.assign(ordRequestObj, ordRequest);
        	orderRequestDetails.push(orderedOrdRequest);
        });
    	console.log(orderRequestDetails);
    	let orderRequestArray = [];
    	orderRequestDetails.forEach(ordRequest => {
    		let ordRequestObj = {};
 			for(var x in ordRequest){
    			switch(x) {
                    case 'farmName': {
                         ordRequestObj['FARM NAME'] = ordRequest[x]
                    	break;
                    }
                    case 'produtName':{
                        ordRequestObj['PRODUCT VARIETY'] = ordRequest[x];
                    	break;
                    }
                    case 'Bunching':{
                        ordRequestObj['BUNCHING'] = ordRequest[x];
                    	break;
                    }
                    case 'coldRmStocks':{
                        ordRequestObj['AVAILABLE STOCKS'] = ordRequest[x];
                        break;
                    }
                    case 'forecastStocks':{
                        ordRequestObj['FORECAST STOCKS'] = ordRequest[x];
                        break;
                    }
                    case 'PackRate':{
                        ordRequestObj['PACK RATE'] = ordRequest[x];
                        break;
                    }
                    case 'Boxes':{
                        ordRequestObj['BOXES'] = ordRequest[x];
                        break;
                    }
                    case 'TotalStems':{
                        ordRequestObj['TOTAL STEMS'] = ordRequest[x];
                    	break;
                    }
                    case 'SalesPrices':{
                        ordRequestObj['SALES PRICE'] = ordRequest[x];
                        break;
                     }
                }
			}
			orderRequestArray.push(ordRequestObj);
		})
        console.log(orderRequestArray);
        helper.convertJsontoCSV(component,orderRequestArray,'Details_Order_Request-Template.csv');
    },
    submitOrderRequest: function(component, event, helper){
        let orderRequests = component.get('v.orderRequestDetails');
        let lines = [];
        orderRequests.forEach(ordRequest => {
            var prodObj = {};
            prodObj['FarmName'] = ordRequest['farmName'];
            prodObj['Name'] = ordRequest['produtName'];
            prodObj['Bunching'] = ordRequest['Bunching'];
            prodObj['PackRate'] = ordRequest['PackRate'];
            prodObj['Boxes'] = ordRequest['Boxes'];
            prodObj['TotalStems'] = ordRequest['TotalStems'];
            prodObj['SalesPrices'] = ordRequest['SalesPrices'];
            prodObj['BoxType'] =  null;
            prodObj['FlowerFood'] =  null;
            prodObj['SleeveType'] =  null;
            prodObj['Tags'] =  null;
            prodObj['LineDescription'] = null;
			prodObj['Truck'] = null;                         
            lines.push(prodObj);                 
        })
        if(lines.length > 0){
            component.set("v.isOrderRequest", true);
            helper.getlookupDetails(component, event,lines);
            component.set("v.tabId", "addProducts");
        }
    }
})