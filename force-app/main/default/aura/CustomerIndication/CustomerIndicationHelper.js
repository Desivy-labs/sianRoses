({
	helperMethod : function() {
		
	},
    fetchCustomerOrder : function(component) 
    {
        var deliveryDate = component.get("v.deliveryDate");
        var action = component.get("c.fetchCustomerIndication");
        action.setParams({"deliveryDate":deliveryDate,"Farm":""});
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log(state);
            if (state === "SUCCESS") 
            {
                var storeResponse = response.getReturnValue();
                console.log(JSON.stringify(storeResponse));
                var solidDetails = [];
                var solidMixedDetails = [];
                var solidRainbowDetails = [];
                var allOrders = [];
                var mixedOrders = [];
                var rainbowOrders = [];
                for(var x in storeResponse)
                {
                    console.log(x);
                    if(x === 'mapCustomerOrders')
                    {
                        for(var acc in storeResponse[x])
                        {
                            
                            if(acc)
                            {
                                
                                for(var opp in storeResponse[x][acc])
                                {
                                    var solidObj = {};
                                    solidObj['solid'] = x;
                                    solidObj['AccountName'] = acc;
                                    solidObj['OpportunityName'] = opp.split('#')[0];
                                    solidObj['OrderId'] = opp.split('#')[1];
                                    solidObj['SolidDetails'] = storeResponse[x][acc][opp];
                                    solidObj['Totals'] = storeResponse['mapTotalValues'][opp.split('#')[1]];
                                    solidDetails.push(solidObj);
                                }
                               
                            }
                        }
                        
                    }
                    else if(x === 'allCustomerOrders')
                    {
                        for(var acc in storeResponse[x])
                        {
                            if(acc)
                            {
                               
                                for(var opp in storeResponse['allCustomerOrders'][acc])
                                {
                                    var allOrderObj = {};
                                    allOrderObj['AllOrders'] = 'allCustomerOrders';
                                    allOrderObj['AccountName'] = acc;
                                    allOrderObj['OpportunityName'] = opp.split('#')[0];
                                    allOrderObj['OrderId'] = opp.split('#')[1];
                                    allOrderObj['allOrderDetails'] = storeResponse['allCustomerOrders'][acc][opp];
                                    allOrderObj['Totals'] = storeResponse['mapTotalValues'][opp.split('#')[1]];
                                    allOrders.push(allOrderObj);
                                }
                                for(var opp in storeResponse['allmixedCustomerOrders'][acc])
                                {
                                    var mixedObj = {}
                                    mixedObj['AllOrders'] = 'allmixedCustomerOrders';
                                    mixedObj['AccountName'] = acc;
                                    mixedObj['OpportunityName'] = opp.split('#')[0];
                                    mixedObj['OrderId'] = opp.split('#')[1].split('_')[0];
                                    for(var mx in storeResponse['allmixedCustomerOrders'][acc][opp])
                                    {
                                        mixedObj['Boxes'] = mx.split("_")[1];
                                        mixedObj['mixedDetails'] = storeResponse['allmixedCustomerOrders'][acc][opp][mx];
                                    }
                                    
                                    mixedObj['Totals'] = storeResponse['mapTotalValueMixed'][opp.split('#')[1]];
                                    allOrders.push(mixedObj);
                                }
                                for(var opp in storeResponse['allRainbowmapCustomerOrders'][acc])
                                {
                                    var rainbowSolidObj = {}
                                    rainbowSolidObj['AllOrders'] = 'allRainbowmapCustomerOrders';
                                    rainbowSolidObj['AccountName'] = acc;
                                    rainbowSolidObj['OpportunityName'] = opp.split('#')[0];
                                    rainbowSolidObj['OrderId'] = opp.split('#')[1].split('_')[0];
                                    for(var bx in storeResponse['allRainbowmapCustomerOrders'][acc][opp])
                                    {
                                        rainbowSolidObj['Boxes'] = bx;
                                        for(var bnch in storeResponse['allRainbowmapCustomerOrders'][acc][opp][bx])
                                        {
                                            rainbowSolidObj['BunchingNo'] = bnch;
                                        	rainbowSolidObj['rainbowDetails'] = storeResponse['allRainbowmapCustomerOrders'][acc][opp][bx][bnch];
                                        }
                                    }
                                    rainbowSolidObj['Totals'] = storeResponse['mapTotalValueRainbow'][opp.split('#')[1]];
                                    allOrders.push(rainbowSolidObj);
                                }
                                
                            }
                        }
                        
                    }
                    else if(x === 'mapCustomerSolidMixOrders')
                    {
                        for(var acc in storeResponse[x])
                        {
                            if(acc)
                            {
                                
                                for(var opp in storeResponse['mapCustomerSolidMixOrders'][acc])
                                {
                                    var solidMixedObj = {};
                                    solidMixedObj['solid'] = 'mapCustomerSolidMixOrders';
                                    solidMixedObj['AccountName'] = acc;
                                    solidMixedObj['OpportunityName'] = opp.split('#')[0];
                                    solidMixedObj['OrderId'] = opp.split('#')[1];
                                    solidMixedObj['SolidDetails'] = storeResponse['mapCustomerSolidMixOrders'][acc][opp];
                                    solidMixedObj['Totals'] = storeResponse['mapTotalValues'][opp.split('#')[1]];
                                    solidMixedDetails.push(solidMixedObj);
                                }
                                
                               
                                for(var opp in storeResponse['mixedSolidOrders'][acc])
                                {
                                    var mixedSolidObj = {}
                                    mixedSolidObj['Mixed'] = 'mixedSolidOrders';
                                    mixedSolidObj['AccountName'] = acc;
                                    mixedSolidObj['OpportunityName'] = opp.split('#')[0];
                                    mixedSolidObj['OrderId'] = opp.split('#')[1].split('_')[0];
                                    for(var mx in storeResponse['mixedSolidOrders'][acc][opp])
                                    {
                                        mixedSolidObj['Boxes'] = mx.split("_")[1];
                                        mixedSolidObj['mixedDetails'] = storeResponse['mixedSolidOrders'][acc][opp][mx];
                                    }
                                    
                                    mixedSolidObj['Totals'] = storeResponse['mapTotalValueMixed'][opp.split('#')[1]];
                                    solidMixedDetails.push(mixedSolidObj);
                                }
                            }
                        }
                    }
                    else if(x === 'mapCustomerSolidRainOrders')
                    {
                        for(var acc in storeResponse[x])
                        {
                            if(acc)
                            {
                                for(var opp in storeResponse[x][acc])
                                { 
                                    var solidObj = {};
                                    solidObj['solid'] = x;
                                    solidObj['AccountName'] = acc;
                                    solidObj['OpportunityName'] = opp.split('#')[0];
                                    solidObj['OrderId'] = opp.split('#')[1];
                                    solidObj['SolidDetails'] = storeResponse[x][acc][opp];
                                    solidObj['Totals'] = storeResponse['mapTotalValues'][opp.split('#')[1]];
                                    solidRainbowDetails.push(solidObj);
                                }
                                
                                for(var opp in storeResponse['rainbowSolidOrders'][acc])
                                {
                                    var rainbowSolidObj = {}
                                    rainbowSolidObj['Rainbow'] = 'rainbowSolidOrders';
                                    rainbowSolidObj['AccountName'] = acc;
                                    rainbowSolidObj['OpportunityName'] = opp.split('#')[0];
                                    rainbowSolidObj['OrderId'] = opp.split('#')[1].split('_')[0];
                                    for(var bx in storeResponse['rainbowSolidOrders'][acc][opp])
                                    {
                                        rainbowSolidObj['Boxes'] = bx;
                                        for(var bnch in storeResponse['rainbowSolidOrders'][acc][opp][bx])
                                        {
                                            rainbowSolidObj['BunchingNo'] = bnch;
                                        	rainbowSolidObj['rainbowDetails'] = storeResponse['rainbowSolidOrders'][acc][opp][bx][bnch];
                                        }
                                    }
                                    rainbowSolidObj['Totals'] = storeResponse['mapTotalValueRainbow'][opp.split('#')[1]];
                                    solidRainbowDetails.push(rainbowSolidObj);
                                }
                                
                            }
                        }
                    }
                    else if(x === 'mixedOrders')
                    {
                        for(var acc in storeResponse[x])
                        {
                            if(acc)
                            {
                                for(var opp in storeResponse[x][acc])
                                {
                                    var mixedObj = {}
                                    mixedObj['Mixed'] = x;
                                    mixedObj['AccountName'] = acc;
                                    mixedObj['OpportunityName'] = opp.split('#')[0];
                                    mixedObj['OrderId'] = opp.split('#')[1].split('_')[0];
                                    for(var mx in storeResponse[x][acc][opp])
                                    {
                                        mixedObj['Boxes'] = mx.split("_")[1];
                                        mixedObj['mixedDetails'] = storeResponse[x][acc][opp][mx];
                                    }
                                    
                                    mixedObj['Totals'] = storeResponse['mapTotalValueMixed'][opp.split('#')[1]];
                                    mixedOrders.push(mixedObj);
                                }
                            }
                        }
                    }
                    else if(x === 'rainbowOrders')
                    {
                        for(var acc in storeResponse[x])
                        {
                            if(acc)
                            {
                                for(var opp in storeResponse[x][acc])
                                {
                                    var rainbowObj = {}
                                    rainbowObj['Rainbow'] = x;
                                    rainbowObj['AccountName'] = acc;
                                    rainbowObj['OpportunityName'] = opp.split('#')[0];
                                    rainbowObj['OrderId'] = opp.split('#')[1].split('_')[0];
                                    for(var bx in storeResponse[x][acc][opp])
                                    {
                                        rainbowObj['Boxes'] = bx;
                                        for(var bnch in storeResponse[x][acc][opp][bx])
                                        {
                                            rainbowObj['BunchingNo'] = bnch;
                                        	rainbowObj['rainbowDetails'] = storeResponse[x][acc][opp][bx][bnch];
                                        }
                                    }
                                    rainbowObj['Totals'] = storeResponse['mapTotalValueRainbow'][opp.split('#')[1]];
                                    rainbowOrders.push(rainbowObj);
                                }
                            }
                        }
                    }
                    
                }
                component.set("v.solidDetails",solidDetails);
                component.set("v.allCombination",allOrders);
                component.set("v.solidMixedDetails",solidMixedDetails);
                component.set("v.solidRainbowDetails",solidRainbowDetails);
                component.set("v.mixedOrders",mixedOrders);
                component.set("v.rainbowOrders",rainbowOrders);
                component.set("v.loadingSpinner",false);
                //console.log(JSON.stringify(storeResponse));
                
            }
            else if (state === "ERROR") 
            {
                component.set("v.loadingSpinner",false);
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if (errors && Array.isArray(errors) && errors.length > 0) {
                    for (var i = 0; i < errors.length; i++) { 
                        message = message +'Error'+ i + ':' + errors[i].message;
                    }
                }
                // Display the message
                console.error(message);
                component.set("v.showMessage",true);
                component.set("v.MessageTitle",'Error');
                component.set("v.messageTheme","slds-theme_error");
                component.set("v.errorMessage",message)
                component.set("v.isErrorAlert",true);
                this.alertActionStatus("Error",message,"error");
            }
        });
        $A.enqueueAction(action);
    },
    
    alertActionStatus : function(title, message,type)
    {
        var showToast = $A.get("e.force:showToast"); 
        showToast.setParams({ 
            'title' : title, 
            'message' : message,
            'type': type
        }); 
        showToast.fire(); 
    },
})