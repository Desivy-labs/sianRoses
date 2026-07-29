({
    afterScriptsLoaded: function(cmp,evt,helper)
    { 
        var currentTab = evt.getSource().get("v.title");
        console.log(currentTab)
        //cmp.set("v.isChangedFarm",false);
        if(cmp.find("getSelectedStatus"))
        {
            var status = cmp.find("getSelectedStatus");
            if(Array.isArray(status))
            {
                for(var x in status)
                {
                    if(status[x].get("v.currentTab").includes(currentTab))
                    {
                        console.log(status[x].get("v.currentTab"))
                        status[x].getCurrentOrders();
                    }
                }
            }
            else
            {
                if(status.get("v.currentTab").includes(currentTab))
                {
                    console.log(status.get("v.currentTab"))
                    status.getCurrentOrders();
                }
            }
        }
        
        
        //cmp.set("v.currentTab",currentTab)
        
        var OrderList = cmp.get("v.OrderList");
        if(!OrderList.length)
        {
            setTimeout(function(){
           		 helper.fetchEvents(cmp);
            }, 1000)
        }
    },
    changeFarm : function(component,event,helper)
    {
        var farm = event.getSource().get("v.value");
        var selectedTab = event.getSource().get("v.name");
        
        console.log(selectedTab)
        component.set("v.loadingSpinner",true);
        if(farm)
        {
            component.set("v.isChangedFarm",true);
            //setTimeout(function(){
                component.set("v.OrderList",null);
           		 helper.fetchEvents(component);
            //}, 1000)
        }
    },
    handleUpdatedTab : function(component,event,helper)
    {
        var evnt = event.getParam("selectedOption"); 
        var selectedFarm = component.get("v.selectedFarm");
        var selectedTab = component.get("v.selectedTab")
        console.log(JSON.stringify(evnt));
        console.log(selectedFarm)
        console.log(selectedTab)
        if(evnt.hasOwnProperty('tabIsChanged'))
        {
            if(evnt.tabIsChanged)
            {
                component.set("v.selectedTab","All");
                component.set("v.isChangedFarm",false)
            }
            
        }
    }
})