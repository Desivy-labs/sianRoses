({
    loadDataToCalendar :function(component,data){  
        
        var mySelectedTab = component.get("v.selectedTab");
        var d = new Date();
        var month = d.getMonth()+1;
        var day = d.getDate();
        var currentDate = d.getFullYear() + '/' +
            (month<10 ? '0' : '') + month + '/' +
            (day<10 ? '0' : '') + day;
        
        if (window.jQuery) 
        {  
            if($)
            {
                $(document).ready(function () {
                    if (typeof $== 'function')
                    {
                        // console.log("test1")
                        //console.log($('.calendar').fullCalendar())
                        //All Calender 
                        $('.calendar').fullCalendar({
                            
                            
                            
                            events: [
                                
                                // my event data
                                
                            ],
                            eventColor: '#FF69B4',
                            eventBorderColor:'#378006',
                            navLinks: true,
                            eventTextColor:'#070104',
                            height: 700,
                            contentHeight:500,
                            aspectRatio:0.25,
                            handleWindowResize:true,
                            //themeSystem:'jquery-ui',
                            dayClick: function(date, jsEvent, view) {
                                console.log(date)
                                
                            }, 
                            
                            header: {
                                left: 'prev,next ,today',
                                center: 'title',
                                right: 'month,basicWeek,basicDay'
                            },
                            defaultDate: currentDate,
                            editable: false,
                            eventLimit: true,
                            
                            events:data,
                            eventRender: function (event, element) {
                                
                                //console.log(event.start._i);
                                $(element).css("font-weight", "bold");
                                if (event.status =='Awaiting Farm Confirmation' ) 
                                {  
                                    //hides this event from the calender
                                    //$('#calendar').fullCalendar('removeEvents', event._id);
                                    element.css({
                                        'background-color': '#F92305',  
                                        'border-color': '#F92305',
                                        'height':'20px',
                                        'Padding':'10px',
                                        'margin':'2px',
                                        'color': '#ffffff',
                                    }); 
                                }
                                
                                else if (event.status =='Partially Confirmed' ) {
                                    element.css({
                                        'background-color': '#8f8f8f',
                                        'border-color': '#8f8f8f',
                                        'height':'20px',
                                        'Padding':'10px',
                                        'margin':'2px',
                                        'color': '#ffffff',
                                    });
                                }
                                    else if (event.status =='Fully Confirmed' ) {
                                        element.css({
                                            'background-color': '#F57A0D',
                                            'border-color': '#F57A0D',
                                            'height':'20px',
                                            'Padding':'10px',
                                            'margin':'2px',
                                            'color': '#ffffff',
                                        });
                                    }
                                        else if (event.status =='Awaiting Grading' ) {
                                            element.css({
                                                'background-color': '#F5C00D',
                                                'border-color': '#F5C00D',
                                                'height':'20px',
                                                'Padding':'10px',
                                                'margin':'2px',
                                                'color': '#ffffff',
                                            });
                                        }
                                            else if (event.status =='In Grading' ) {
                                                element.css({
                                                    'background-color': '#D2F50D',
                                                    'border-color': '#D2F50D',
                                                    'height':'20px',
                                                    'Padding':'10px',
                                                    'margin':'2px',
                                                    'color': '#ffffff',
                                                });
                                            }
                                                else if (event.status =='Packed' ) {
                                                    element.css({
                                                        'background-color': '#1BF373',
                                                        'border-color': '#1BF373',
                                                        'height':'20px',
                                                        'Padding':'10px',
                                                        'margin':'2px',
                                                        'color': '#ffffff',
                                                    });
                                                }
                                                    else if (event.status =='Awaiting Delivery' ) {
                                                        element.css({
                                                            'background-color': '#1BF373',
                                                            'border-color': '#1BF373',
                                                            'height':'20px',
                                                            'Padding':'10px',
                                                            'margin':'2px',
                                                            'color': '#ffffff',
                                                        });
                                                    }
                                                        else if (event.status =='Dispatched' ) {
                                                            element.css({
                                                                'background-color': '#21AF6B',
                                                                'border-color': '#21AF6B',
                                                                'height':'20px',
                                                                'Padding':'10px',
                                                                'margin':'2px',
                                                                'color': '#ffffff',
                                                            });
                                                        }
                                element.click(function(e) 
                                              {
                                                  e.preventDefault();
                                                  
                                                  console.log(event);
                                                  $("#eventInfo").html('<b>Account:</b> '+event.description);
                                                  $("#status").html('<b>Status:</b> '+event.status);
                                                  $("#fagent").html('<b>Freight Agent:</b>'+event.agent);    
                                                  $("#eventLink").attr('href', event.url)
                                                  $("#eventContent").dialog({ modal: true,
                                                                             title: event.title,
                                                                             
                                                                             height:'auto',
                                                                             
                                                                             
                                                                             width:200}).prev(".ui-dialog-titlebar").css("background","#FF69B4");
                                                  
                                                  
                                                  
                                              });
                                
                            },
                            
                        });
                        
                        
                        var dates = $(".calendar").fullCalendar('getDate');
                        console.log(dates)
                        //var dat = $(".calendar").fullCalendar('getDate').month()
                        //var month_int = date.getMonth();
                        //console.log(dat);
                        //Awaiting Farm Confirmation
                        
                    }    
                })
            }
        }
        
        
    },
    
   
    
    formatFullCalendarData : function(component,records) {
        var josnDataArray = [];
        var selectedOptions = ["Awaiting Grading","In Grading","Awaiting Delivery"];
        for(var i = 0;i < records.length;i++){
            if(!selectedOptions.includes(records[i].Processing_Status__c))
            {
                josnDataArray.push({
                    'title':records[i].Name,
                    'status':records[i].Processing_Status__c,
                    'start':records[i].Delivery_Date__c,
                    'id':records[i].Id,
                    'url':'/lightning/r/Order__c/'+records[i].Id+'/view',
                    'description':records[i].Account_Name__c,
                    'agent':records[i].Freight_AgentN__c
                    
                });
            }
        } 
        return josnDataArray;
    },
 
     
    fetchEvents : function(component)
    {
        var selectedTab = component.set("v.selectedOptionTab");
        var selectedFarm = component.get("v.selectedFarm");
        var action = component.get("c.getAllOrders"); 
        action.setParams({"status":'','farm':selectedFarm});
        var self = this;
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(component.isValid() &&  state === "SUCCESS"){
                if(selectedTab)
                {
                    console.log(selectedTab)
                    component.set("v.selectedTab",selectedTab);
                }
                
                component.set("v.loadingSpinner",false);
                component.set("v.rawData",response.getReturnValue()); 
               //this.setOrderByStatus(component, 'HQ Confirmation', response.getReturnValue());
                var josnArr = self.formatFullCalendarData(component,response.getReturnValue());
                self.loadDataToCalendar(component,josnArr);
                component.set("v.OrderList",josnArr); 
            }
        });
         
        $A.enqueueAction(action); 
    },
    
    
    setOrderByStatus : function(component, pstatus)
    { 
        
        var allOrders = component.get("v.rawData"); 
 
        var selectedOrders = [];
        
        for(var x in allOrders)
        {
            console.log(allOrders[x].status);
            
            if(allOrders[x].Progression_Status__c == pstatus)
            {
                
                selectedOrders.push(allOrders[x]);
            }
           
        }
        
    
        
         var josnArr = this.formatFullCalendarData(component,selectedOrders);
          this.loadDataToCalendar(component,josnArr);
         component.set("v.OrderList",josnArr);
        
    }
    
    
})