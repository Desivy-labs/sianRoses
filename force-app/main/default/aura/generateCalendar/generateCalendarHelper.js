({
	helperMethod : function() {
		
    },
    loadDataToCalendar :function(component,data){  
        var myTab = component.get("v.currentTab");
        var d = new Date();
        var month = d.getMonth()+1;
        var day = d.getDate();
        var currentDate = d.getFullYear() + '/' +
            (month<10 ? '0' : '') + month + '/' +
            (day<10 ? '0' : '') + day;
        
        console.log('DDDDDDDDDDDDDD')
        
        //All Calender 
        if (window.jQuery) 
        {  
            if($)
            {
                $(document).ready(function () {
                if (typeof $== 'function')
                {
                    //$('.calendar').fullCalendar('removeEvents');
                    $('.calendar').fullCalendar({
                        
                        
                        
                        events: [
                            
                            // my event data
                            
                        ],
                        eventColor: '#FF69B4',
                        //eventBorderColor:'#378006',
                        navLinks: true,
                        eventTextColor:'#070104',
                        height: 700,
                        contentHeight:500,
                        aspectRatio:0.25,
                        handleWindowResize:true,
                        //themeSystem:'jquery-ui',
                        dayClick: function(date, jsEvent, view) {
                            console.log('EEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE');
                            
                            // $(this).css('background-color', 'white');
                            
                        },
                        /* Opens order in a new tab
             eventClick: function(event) {
                if (event.url) {
                  window.open(event.url);
                  return false;
                }
              }, */
                        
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
                                                'color': '#000000',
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
                    $('.calendar').fullCalendar('rerenderEvents' );
                }
                })
            }
        } 

        //Awaiting Farm Confirmation
        
        
        
        
    },
    formatFullCalendarData : function(component,events) {
        var josnDataArray = [];
        if (typeof $== 'function')
        {
            //$(".calendar").fullCalendar( 'removeEvents');
            var status = component.get("v.currentTab");
            console.log(status);
            for(var i = 0;i < events.length;i++){
                josnDataArray.push({
                    'title':events[i].Name,
                    'status': status.includes('Dispatched') ? events[i].Progression_Status__c: status.includes('Packed') ? events[i].Packing_Status__c :  events[i].Processing_Status__c,
                    'start':events[i].Delivery_Date__c,
                    'id':events[i].Id,
                    'url':'/lightning/r/Order__c/'+events[i].Id+'/view',
                    'description':events[i].Account_Name__c,
                    'agent':events[i].Freight_AgentN__c
                    
                });
            }
        }
        return josnDataArray;
    },
    fetchEvents : function(component)
    {
        var selectedFarm = component.get("v.selectedFarm");
        var myTab = component.get("v.currentTab");
        var action = component.get("c.getAllOrders"); 
        action.setParams({"status":myTab,'farm':selectedFarm});
        var self = this;
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(component.isValid() &&  state === "SUCCESS"){
                
                component.set("v.rawData",response.getReturnValue()); 
                //this.setOrderByStatus(component, 'HQ Confirmation', response.getReturnValue());
                if (typeof $== 'function')
                {
                    var josnArr = self.formatFullCalendarData(component,response.getReturnValue());
                    self.loadDataToCalendar(component,josnArr);
                    component.set("v.OrderList",josnArr); 
                }
                
            }
        });
        
        $A.enqueueAction(action); 
    },
})