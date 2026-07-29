({
	myAction : function(component, event, helper) {
		
	},
    afterScriptsLoaded2 : function(component, event, helper)
    {
        console.log("GGGGGGGGGGGGGGGGGGGGGGGGGGg")
        console.log(component.get("v.currentTab"))
        var obj = {'farm':component.get("v.selectedFarm"),'selectedTab':component.get("v.currentTab"),'tabIsChanged':component.get("v.farmHasChanged")};
        console.log(JSON.stringify(obj));
        var compEvent = component.getEvent("selectedValue");
        compEvent.setParams({"selectedOption" : obj });  
        // fire the event  
        compEvent.fire();
        
          helper.fetchEvents(component);
    }
})