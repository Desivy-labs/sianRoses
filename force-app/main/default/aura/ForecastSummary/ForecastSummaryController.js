({
	myAction : function(component, event, helper) {
		
	},
    doInit : function(component, event, helper) {
        var currentDate=new Date().toJSON().slice(0,10);
        component.set("v.selectWeek",helper.getWeekNumber(new Date()));
        component.set("v.isforecastSpinner",true);
        
		helper.fetchForecastSummaryRecords(component);
        var year = new Date().getFullYear();
        helper.getDateRangeOfWeek(helper.getWeekNumber(new Date()), year);
	},
    search: function(component, event, helper) {
        component.set("v.isforecastSpinner",true);
        helper.fetchForecastSummaryRecords(component);
    },
    genereatePDF : function(component, event, helper) {
        var selectedWeek = component.get("v.selectWeek");
        var selectedFarm = component.get("v.selectedFarm");
		 var genPDF = $A.get("e.force:navigateToURL");
            genPDF.setParams({
              "url": "/apex/ForecastSummaryPDF?selectWeek="+selectedWeek+'&selectedFarm='+selectedFarm,
              "isredirect": "true"
            });
            genPDF.fire();
	},
    genereateCSV : function(component, event, helper)
    {
         var selectedWeek = component.get("v.selectWeek");
         var selectedFarm = component.get("v.selectedFarm");
        var genCSV = $A.get("e.force:navigateToURL");
        genCSV.setParams({
            "url": "/apex/ForecastSummaryCSV?selectWeek="+selectedWeek+'&selectedFarm='+selectedFarm,
            "isredirect": "true"
        });
        genCSV.fire();
    },
    
})