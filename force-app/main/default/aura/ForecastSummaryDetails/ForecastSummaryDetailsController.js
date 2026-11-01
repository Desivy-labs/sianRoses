({
	myAction : function(component, event, helper) {
		
	},
    doInit : function(component, event, helper) {
        try{
             console.log("INIT START");
            var currentDate=new Date().toJSON().slice(0,10);
            component.set("v.selectWeek",helper.getWeekNumber(new Date()));
            component.set("v.isForecastSpinner",true);
            var weeks = [];
            for (var i = 1; i <= 52; i++) {
                weeks.push({ label: 'Week ' + i, value: i });
            }
            component.set("v.weekOptions", weeks);
            helper.fetchAvailableForecastByLength(component);
            //helper.fetchForecastSummaryRecords(component);
            var year = new Date().getFullYear();
            helper.getDateRangeOfWeek(helper.getWeekNumber(new Date()), year);
        } catch (e) {
            console.error('INIT FAILED', e);
            component.set("v.isForecastSpinner", false);
        }
	},
    search: function(component, event, helper) {
        component.set("v.isForecastSpinner",true);
       
        if(component.get("v.isConfirmedOrders")){
            helper.fetchConfirmedSummaryOrder(component);
        } else if(component.get("v.isWeeklySummary")){
            helper.fetchWeeklySummary(component);
        } else {
            //helper.fetchForecastSummaryRecords(component);
            helper.fetchAvailableForecastByLength(component);
        }
        if (component.get("v.isForecastAvailabilityPerVariety")) {
            helper.fetchAvailableForecast(component);
        }
    },
    generatePDF : function(component, event, helper) {
        var selectedWeek = component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
        var selectedTab = component.get("v.selectedTab");
        var extraDaysBeforeMonday = component.get("v.extraDaysBeforeMonday") != null ? component.get("v.extraDaysBeforeMonday") : '' ;
		 var genPDF = $A.get("e.force:navigateToURL");
            genPDF.setParams({
              "url": "/apex/ForecastSummaryDetailsPDF?selectWeek="+selectedWeek+'&selectedFarm='+selectedFarm+'&extraDaysBeforeMonday='+extraDaysBeforeMonday+'&typeOfForecast='+selectedTab,
              "isredirect": "true"
            });
            genPDF.fire();
	},
    generateCSV : function(component, event, helper)
    {
        var selectedWeek = component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
        var selectedTab = component.get("v.selectedTab");
        var extraDaysBeforeMonday = component.get("v.extraDaysBeforeMonday") != null ? component.get("v.extraDaysBeforeMonday") : '';
        var genCSV = $A.get("e.force:navigateToURL");
        genCSV.setParams({
            "url": "/apex/ForecastSummaryDetailCSV?selectWeek="+selectedWeek+'&selectedFarm='+selectedFarm+'&extraDaysBeforeMonday='+extraDaysBeforeMonday+'&typeOfForecast='+selectedTab,
            "isredirect": "true"
        });
        genCSV.fire();
    },
    generateByLengthPDF : function(component, event, helper)
    {
        var selectedWeek = component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
        var extraDaysBeforeMonday = component.get("v.extraDaysBeforeMonday") != null ? component.get("v.extraDaysBeforeMonday") : '' ;
		 var genPDF = $A.get("e.force:navigateToURL");
            genPDF.setParams({
              "url": "/apex/ForecastSummaryDetailsByLengthPDF?selectWeek="+selectedWeek+'&selectedFarm='+selectedFarm+'&extraDaysBeforeMonday='+extraDaysBeforeMonday,
              "isredirect": "true"
            });
            genPDF.fire();
    },
    generateByLengthCSV : function(component, event, helper)
    {
        var selectedWeek = component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
        var extraDaysBeforeMonday = component.get("v.extraDaysBeforeMonday") != null ? component.get("v.extraDaysBeforeMonday") : '' ;
        var genPDF = $A.get("e.force:navigateToURL");
        genPDF.setParams({
            "url": "/apex/ForecastSummaryDetailsByLengthCSV?selectWeek="+selectedWeek+'&selectedFarm='+selectedFarm+'&extraDaysBeforeMonday='+extraDaysBeforeMonday,
            "isredirect": "true"
        });
        genPDF.fire();
    },
    generateConfirmedOrderCSV : function(component, event, helper){
        var confirmedOrder = component.get('v.farmConfirmedSummaryOrders');
        if (!confirmedOrder || !confirmedOrder.weekDates) {
            console.error('Invalid export object', confirmedOrder);
            return;
        }
        helper.downloadConfirmedSummaryCSV(component, confirmedOrder);
    },
    generateForecastPerVartyCSV : function(component, event, helper){
        var availableForecastPerVariety = component.get('v.farmAvailableForecasts');
        if (!availableForecastPerVariety || !availableForecastPerVariety.weekDates) {
            console.error('Invalid export object', availableForecastPerVariety);
            return;
        }
        helper.downloadAvailableForecastPerVarietyCSV(component, availableForecastPerVariety);
    },
    generateForecastPerLengthCSV : function(component, event, helper){
        var availableForecastPerLength = component.get('v.availableForecastPerLength');
        if (!availableForecastPerLength || !availableForecastPerLength.weekDates) {
            console.error('Invalid export object', availableForecastPerLength);
            return;
        }
        helper.downloadAvailableForecastPerLengthCSV(component, availableForecastPerLength);
    },
    generateWeeklySummaryCSV : function(component, event, helper){
        var weeklySummary = component.get('v.weeklySummary');
        if (!weeklySummary || !weeklySummary.rows) {
            console.error('Invalid export object', weeklySummary);
            return;
        }
        helper.downloadWeeklySummaryCSV(component, weeklySummary);
    },
    forecastStockAction : function(component, event, helper)
    {
        try{
            var title = event.getSource().get("v.title");
            console.log(title)
            component.set('v.selectedTab', title);
            component.set("v.isWeeklySummary", false);
            if(title.includes('Daily Breakdown'))
            {
                component.set("v.isForecastAvailabilityPerLength",true);
                component.set("v.isConfirmedOrders", false);
                component.set('v.isForecastAvailabilityPerVariety', false);
            }
            else if(title.includes('Confirmed Orders'))
            {
                helper.fetchConfirmedSummaryOrder(component);
                component.set("v.isConfirmedOrders", true);
                component.set("v.isForecastAvailabilityPerLength",false);
                component.set('v.isForecastAvailabilityPerVariety', false);
            }
            if(title.includes('Stock Per Farm')){
                component.set('v.isForecastAvailabilityPerVariety', true);
                component.set("v.isConfirmedOrders", false);
                component.set("v.isForecastAvailabilityPerLength",false);
                helper.fetchAvailableForecast(component);
            }
            if(title.includes('Weekly Summary')){
                component.set("v.isWeeklySummary", true);
                component.set('v.isForecastAvailabilityPerVariety', false);
                component.set("v.isConfirmedOrders", false);
                component.set("v.isForecastAvailabilityPerLength",false);
                helper.fetchWeeklySummary(component);
            }
        }
        catch (e) {
            console.error('INIT FAILED', e);
            component.set("v.isForecastSpinner", false);
        } 
    }, 
    handleWeekChange : function(component, event, helper){
        var year = new Date().getFullYear();
        helper.getDateOfWeek(event.getSource().get("v.value"), year)
    },
    excludeNegative : function(component, event, helper){
        let isChecked = event.getSource().get("v.checked");
        let summary = component.get("v.availableForecastPerLengthRcrds");
        if(isChecked){
            for (let i = 0; i < summary.length; i++) {
                var records = summary[i]['forecastDetails'];
                records.forEach(function(item) {
                    for (var key in item) {
                        if (item.hasOwnProperty(key)) {
                            // Only touch numeric values
                            if (typeof item[key] === 'number' && item[key] < 0) {
                                item[key] = 0;
                            }
                        }
                    }
                }) 
            }
            component.set("v.availableForecastPerLengthRcrds", summary);
        }
        
    },
    selectLastWeekHarvest : function(component, event, helper){
        let isChecked = event.getSource().get("v.checked");
        component.set("v.isLastWeekharvest", isChecked);
        if(component.get("v.isConfirmedOrders")){
            helper.fetchConfirmedSummaryOrder(component);
        } 
    }

    
})