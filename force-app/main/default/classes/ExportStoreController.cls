public class ExportStoreController {
    
    public String deliverDate { get; set; }
    public String qrCode { get; set; }
    public String accountName {get;set;}
    public String shippingAddress {get;set;}
    public String deliveryDate {get;set;}
    public String consignmentNumber {get;set;}
    public List<productWrapper> products {get;set;}
    public String boxNumber {get;set;}
    public String mixedboxNumber {get;set;}
    public String totalBoxes {get;set;}
    public String AccountId {get;set;}
    public String orderId {get;set;}
    public String boxDetails; 
    public Decimal sumPackRate{get;set;}
    public set<String>  stockedInProds = new set<String>();
    public map<String,list<object>> boxSpecification = new map<String,list<object>>();
    public String userFarm; 
    public String boxLabelFarm {get;set;}
    public String orderType{get;set;}
    public integer isError {get;set;}
    public String errorMsg {get;set;}
    public List<Integer> totalBoxesList {get;set;}
    public String shortenedQR {get;set;}
    public String deliveryDetails {get;set;}
    public String mixedLength{get;set;}
    public String expBox{get;set;}
    public String rainbowLength{get;set;}
    public String totalPackrate{get;set;}
    public set<String> mixedRainboxLength{get;set;}
    public String subAccount{get;set;}
    public String typeoforder{get;set;}
    
    //parameters 
    //ACC=OMNIFLORA&S=POBOX2333&DD=334343&CN=4352334435&V=BELLAROSE405P00S6BELLAROSE805P00S6BELLAROSE100&B=105P00S6205P00S630&PR=6005P00S68005P00S6888&BNO=2&TB=5&ACCID=0010E00000JzBs3QAF&OID=a060E000001QmkjQAC&TPR=2312';
    
    public Final String ACCOUNTNAME_PARAM ='ACC';
    public Final String SHIPPING_PARAM  ='S';
    public Final String DDATE_PARAM  ='DD';
    public Final String CONSIGNMENTNUMBER_PARAM  ='CN';
    public Final String ORDERPRODUCT_PARAM  ='OP';
    public Final String VARIETY_PARAM  = 'V';
    public Final String BUNCHING_PARAM  ='B';
    public Final String PRATE_PARAM  ='PR';
    public Final String TOTALPACKRATE_PARAM  ='TPR';
    public Final String BOXNO_PARAM  ='BNO';
    public Final String MIXRAINBWBOXNO_PARAM  ='MRBNO';
    public Final String TOTALBOXES_PARAM  ='TB';
    public Final String ACCOUNTID_PARAM  ='ACCID';
    public Final String ORDERID_PARAM  ='OID';
    public Final String TOTALSTEMS_PARAM  ='TS';
    public Final String FARM_PARAM  ='FARM';
    public Final String LENGTH_PARAM  ='LEN';
    public Final String ORDERTYPE_PARAM  ='OTYPE';
    public Final String productSeparator = '5P00S6';
    //public Final String DeliveryDetails_PARAM = 'VD';
    
    public String pdfUrl;
    public String decodeBase64;
    public String shortQRCode;
    public String qrImageUrl{get; set;} 
    public List<SelectOption> activity{get;set;}
    public string selectedActivity {get;set;}    
    
    public ExportStoreController(ApexPages.StandardController controller) 
    {
        activity = New List<SelectOption>();
        activity.add(new SelectOption('Stock In', 'Stock In'));
        activity.add(new SelectOption('Stock Out', 'Stock Out'));
        activity.add(new SelectOption('Check Box Label', 'Check Box Label'));
        
        
        errorMsg = 'Scan Box Label to proceed...';
        isError = 2;
        shortenedQR = ''; 
        
        
        qrImageUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=';
        system.debug('====================================>param '+apexpages.currentpage().getparameters());
        if(apexpages.currentpage().getparameters().containsKey('qurl'))
        {
            system.debug('====================================>param '+apexpages.currentpage().getparameters().get('qrcode'));
            String pdfUrl=Apexpages.currentPage().getUrl();           
            if(pdfUrl != null  && pdfUrl != '')
            {
                //pdfUrl = pdfUrl.substringAfter('/apex/ExportBoxLabel?'); 
                pdfUrl = apexpages.currentpage().getparameters().get('qrcode');
                //pdfUrl = pdfUrl.remove('qurl=component');
                
                System.debug('UUUUUUUUUUUUUUUUUUUUUUUU  pdfUrl   '+pdfUrl);
                
                String target = '%3D';
                String replacement = '=';
                String base64Encoded = pdfUrl.replace(target, replacement);
                system.debug('====================================>param '+pdfUrl);
                Blob afterblob = EncodingUtil.base64Decode(base64Encoded);
                
                shortQRCode = afterblob.toString();
                system.debug('=========================================>'+shortQRCode);
                decodeBase64 = createQrString(shortQRCode); 
                
                qrImageUrl += base64Encoded;
                System.debug('PPPPPPPPPPPPPPPPPP  qrImageUrl   '+decodeBase64);
                //qrImageUrl   CN=NoValue&OP=a070E000002i879QAA5P00S6a070E000002i8JzQAI&
                qrCode = decodeBase64;
                displayQRCode();
            }
        }
        
        
        
        userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;   
        
    }
    
 
      
    public Map<Integer, String> boxToQRCode
    {
        get
        {
            if(boxToQRCode==null)
            {
                boxToQRCode = new Map<Integer, String>();
                String  qrApi = 'https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=';
                
                if(shortQRCode != null)
                {
                    String currentQRString = shortQRCode;
                    String oldBoxNoParam;
                    Integer totalBoxes;
                    
                    for(String s: currentQRString.split('&'))
                    {
                        system.debug('String Content========================>'+s);
                        if(s.contains(BOXNO_PARAM+'='))
                        {
                            oldBoxNoParam = s;
                        }
                        if(s.contains(TOTALBOXES_PARAM+'='))
                        {
                            totalBoxes = Integer.valueOf(s.substringAfter('='));
                            
                            if(totalBoxes == 0)
                            {
                                totalBoxes = 1;
                            }
                        }
                    }
                    
                    if(totalBoxes != null)
                    {
                        for(Integer i=1; i<=totalBoxes; i++)
                        {
                            String newBoxNo = BOXNO_PARAM+'='+i;
                            
                            String replacedString = currentQRString.replace(oldBoxNoParam, newBoxNo);
                            String myBase64String = EncodingUtil.base64Encode(Blob.valueof(replacedString)); 
                            String newQRString  = qrApi + myBase64String;
                            
                            boxToQRCode.put(i, newQRString);
                        }
                        System.debug('MMMMM MAP: '+boxToQRCode);
                    }
                    
                }
                
                
            }
            return boxToQRCode;
        }
        
        set;        
    }
    
    public void displayQRCodeCheckIn_HW() 
    {
        
        system.debug('==================================>qrCode'+qrCode);
        
        errorMsg  = '';
        try
        {
            shortenedQR = qrCode;
            if (shortenedQR.length() > 254)
            {
                shortenedQR = shortenedQR.substring(0,254);
                system.debug('==================================>shortenedQR'+shortenedQR);
            }
            
            Blob afterblob = EncodingUtil.base64Decode(qrCode);
            
            String shortbase64 = afterblob.toString();
            qrCode = createQrString(shortbase64); 
            
        }
        catch (Exception ex)
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'ERROR PARSING QR CODE :  '+ ex.getMessage()));
            isError = 1;
            errorMsg  = 'ERROR PARSING QR CODE :  '+ ex.getMessage();
            
            return;
            
        }
        System.debug('isError  ---1111'+isError);    
        //query if already check in 
        
        for (Stock_In__c stockIn :[SELECT Id from Stock_In__c where Export_QR__c = :shortenedQR limit 1])
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'Export box already scanned in!'));
            isError = 1;
            errorMsg  = 'Export box already scanned in!';
            return ;
        }
        
        System.debug('isError  ---222'+isError);    
        
        displayQRCode();
        
        System.debug('isError  ---4444'+isError);    
        
        if (isError == 1)
        {
            return;
        }
        
        isError = saveStockIn();
         if (isError == 1)
        {
            return;
        }
        else
        {
            errorMsg = 'Box stocked out of Export warehouse successfully. Scan another...'; 
        }
         
         
    }
    
    public void  displayQRCodeCheckOut_HW()
    {  
        
        
        isError = 0;
        errorMsg  = '';
        try
        {
            
            shortenedQR = qrCode;
            if (shortenedQR.length() > 254)
            {
                shortenedQR = shortenedQR.substring(0,254);
            }
            
            Blob afterblob = EncodingUtil.base64Decode(qrCode);
            String shortbase64 = afterblob.toString();
            qrCode = createQrString(shortbase64); 
            
        }
        catch (Exception ex)
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'ERROR PARSING QR CODE :  '+ ex.getMessage()));
            isError = 1;
            errorMsg  = 'ERROR PARSING QR CODE :  '+ ex.getMessage();
            
            return;
            
        }
        
        //check if stock in exist
        List<Stock_In__c> stockIns  =  [SELECT Id from Stock_In__c where Export_QR__c = :shortenedQR limit 1];
        SYSTEM.DEBUG('stockIns ==>'+stockIns);
        if (stockIns.isEmpty())
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'Export box has not been scanned in to export store!'));
            isError = 1;
            errorMsg  = 'Export box has not been scanned in to export store!';
            return;
        }
        
        //query if already check out 
        for (Stock_Out__c stockout :[SELECT Id from Stock_Out__c where Export_QR__c = :shortenedQR limit 1])
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'Export box already scanned out!'));
            isError = 1;
            errorMsg  = 'Export box already scanned out!';
            return;
        }
        
        displayQRCode();
        
        if (isError == 1)
        {
            return;
        }
        
        isError = saveStockOut();
        if (isError == 1)
        {
            return;
        }
        else
        {
            errorMsg = 'Box stocked out of Export warehouse successfully. Scan another...'; 
        }
        
    }
    
      public void  displayQRCodeHW()
    {  
        
        
        isError = 0;
        errorMsg  = '';
        try
        {
            
            shortenedQR = qrCode;
            if (shortenedQR.length() > 254)
            {
                shortenedQR = shortenedQR.substring(0,254);
            }
            
            Blob afterblob = EncodingUtil.base64Decode(qrCode);
            String shortbase64 = afterblob.toString();
            qrCode = createQrString(shortbase64); 
            
        }
        catch (Exception ex)
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'ERROR PARSING QR CODE :  '+ ex.getMessage()));
            isError = 1;
            errorMsg  = 'ERROR PARSING QR CODE :  '+ ex.getMessage();
            
            return;
            
        }
        
        //check if stock in exist
        List<Stock_In__c> stockIns  =  [SELECT Id from Stock_In__c where Export_QR__c = :shortenedQR limit 1];
        SYSTEM.DEBUG('stockIns ==>'+stockIns);
        if (stockIns.isEmpty())
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'Export box IS NOT scanned in to export store'));
            isError = 1;
            errorMsg  = 'Export box IS NOT scanned in to export store';
            
        }
        
        //query if already check out 
        for (Stock_Out__c stockout :[SELECT Id from Stock_Out__c where Export_QR__c = :shortenedQR limit 1])
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'Export box ALREADY scanned out of Export'));
            isError = 1;
            errorMsg  = 'Export box ALREADY scanned out of Export';
           
        }
        
        displayQRCode();
        
       
       
    }
    
    public PageReference generatePDF() 
    {
        isError = 0;
        errorMsg  = '';
        
        try
        {
            
            displayQRCode();
        }
        catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'ERROR PARSING QR CODE :  '+ e.getMessage()));
            
            return null;
        }
        
        return Page.ExportStoreCheckOut_save;     
    }
    
    
    
    public void displayQRCode() 
    {
        isError = 0;
        errorMsg  = '';
        
        boxDetails = '';
        
        if (qrCode == null || qrCode.length() == 0)
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Error Scanning QR code. Please try again.'));
            isError = 1;
            errorMsg  ='Error Scanning QR code. Please try again.';
            return;
            
        }
        
        
        system.debug('PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP  qrCode '+qrCode);
        
        
        System.PageReference pageReference = new System.PageReference('/?' + qrCode);
        Map<String,String> parameters = pageReference.getParameters();
        
        
        if (parameters == null || parameters.isEmpty())
        {
            
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Error Scanning QR code. Please try again.'));
            isError = 1;
            errorMsg  ='Error Scanning QR code. Please try again.';
            return;
            
        }
        
        
        if (!parameters.containsKey(ACCOUNTNAME_PARAM) || !parameters.containsKey(SHIPPING_PARAM) || !parameters.containsKey(DDATE_PARAM) || !parameters.containsKey(CONSIGNMENTNUMBER_PARAM))
        {
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'The QR code scanned is not valid. Please try again.'));
            
            isError = 1;
            errorMsg  ='The QR code scanned is not valid. Please try again.';
            return;
            
            
        }
        
        try
        {
            subAccount = '';
            typeoforder = '';
            set<String>  stockedInProds = new set<String>();
            map<String,list<object>> boxSpecification = new map<String,list<object>>();
            
            accountName = parameters.get(ACCOUNTNAME_PARAM);
            boxDetails += '<strong>Customer Name: </strong> '+accountName +'     <br/>';
            shippingAddress = parameters.get(SHIPPING_PARAM);
            boxDetails += '<strong>Shipping Address: </strong>'+shippingAddress +'      <br/>';
            deliveryDate = parameters.get(DDATE_PARAM);
            boxDetails += '<strong>Delivery Date: </strong>  '+deliveryDate +'    <br/>';
            consignmentNumber = parameters.get(CONSIGNMENTNUMBER_PARAM);
            boxDetails += '<strong>Consignment Number: </strong>  '+consignmentNumber +'    <br/>'; 
            String orderProductString = parameters.get(ORDERPRODUCT_PARAM);
            String varietyString = parameters.get(VARIETY_PARAM);
            //varietyString = varietyString.removeStart(productSeparator);
            String bunchingString = parameters.get(BUNCHING_PARAM);
            String prateString = parameters.get(PRATE_PARAM);
            String lengthString = parameters.get(LENGTH_PARAM);
            //lengthString = lengthString.removeStart(productSeparator);
            String qtyString = parameters.get(TOTALSTEMS_PARAM);
            boxNumber = parameters.get(BOXNO_PARAM);
            mixedboxNumber = parameters.get(MIXRAINBWBOXNO_PARAM);
            totalBoxes = parameters.get(TOTALBOXES_PARAM);
            AccountId = parameters.get(ACCOUNTID_PARAM);
            mixedLength = prateString;
            orderId = parameters.get(ORDERID_PARAM);
            boxLabelFarm = parameters.get(FARM_PARAM);
            orderType = parameters.get(ORDERTYPE_PARAM);
            totalPackrate = parameters.get(TOTALPACKRATE_PARAM);
            
            boxDetails += '<strong>Box Number: </strong> '+boxNumber +' of '+ totalBoxes+'  <br/>';
            boxDetails += '<strong>Order Type: </strong> '+parameters.get(ORDERTYPE_PARAM)+'  <br/>';
            boxDetails += '<strong>Order Reference Code: </strong> '+parameters.get(ORDERID_PARAM)+'  <br/>';
            String  userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
            if (orderId != null)
            {
                deliveryDetails = [SELECT Id, Additional_Delivery_Information__c FROM Order__c WHERE Id =: orderId Limit 1 ].Additional_Delivery_Information__c;
                
                expBox = 'PL_' + orderId +'_' + (system.now()+10800);
            }
            
            system.debug('Additional Delivery Information: ' + deliveryDetails );
            System.debug('EEEEEEEEEEEEE  varietyString '+varietyString);
            System.debug('PPPPPPPPPPPPPPP  QR Code '+qrCode);
            System.debug('PPPPPPPPPPPPPPP  Id String '+orderProductString);
            List<String> orderProductIdList = orderProductString.split(productSeparator);
            List<String> varietyList = varietyString.split(productSeparator);
            List<String> bunchingList = bunchingString.split(productSeparator);
            List<String> prateList = prateString.split(productSeparator);
            List<String> lengthList = lengthString.split(productSeparator);
            List<String> qtyList = qtyString.split(productSeparator);
            mixedRainboxLength = new set<String>();
            totalBoxesList = new List<Integer>();
            Integer allBoxes = Integer.valueOf(totalBoxes);
            Integer i=1;
            if(allBoxes < 1)
            {
                allBoxes = 1;
            }
            for(integer l =0;l<lengthList.size(); l++ )
            {
                mixedRainboxLength.add(lengthList[l]);
            }
            
            for(i=1;   i<=allBoxes;   i++)
            {
                totalBoxesList.add(i);
            }
            System.debug(bunchingList);
            System.debug(bunchingList.size());
            
            System.debug(bunchingString);
            System.debug(bunchingList);
            System.debug(bunchingList.size());
            
            products = new List<productWrapper> ();
            boxDetails += ' <br/>BOX DETAILS:<BR/>';
            system.debug('PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP orderProductIdList: '+orderProductIdList);
            system.debug('PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP QR Code: '+qrCode);
           
            subAccount = '';
            typeoforder = '';
            for(Order_Product__c orderProd:[SELECT Id,Name,Type_of_Mixed_Order__c,Sub_Account__c FROM Order_Product__c WHERE Id IN:orderProductIdList OR Number_of_Boxes__c IN:orderProductIdList])
            {
                subAccount = orderProd.Sub_Account__c;
                typeoforder = orderProd.Type_of_Mixed_Order__c;
                system.debug('============================================>'+orderProd.name);
            }
            system.debug('varietyList==========================>'+varietyList);
            Decimal sumPckRate = 0;
            for (Integer x = 0;  x < varietyList.size();  x++)
            {
                productWrapper prod = new productWrapper();
                Map<String, Object> obj = new Map<String, Object>();
                if(orderProductIdList.size() == 1)
                {
                    obj.put('Reference', orderProductIdList[0]);
                    obj.put(orderProductIdList[0],prateList[x]);
                	obj.put(orderProductIdList[0],varietyList[x]);
                    stockedInProds.add(orderProductIdList[0]);
                	system.debug('stockedInProds====================================>'+stockedInProds);
                	prod.orderProdId = orderProductIdList[0];
                }
                else
                {
                    obj.put('Reference', orderProductIdList[x]);
                    obj.put(orderProductIdList[x],prateList[x]);
                    obj.put(orderProductIdList[x],varietyList[x]);
                    stockedInProds.add(orderProductIdList[x]);
                	system.debug('stockedInProds====================================>'+stockedInProds);
                	prod.orderProdId = orderProductIdList[x];
                }
                obj.put('Variety', varietyList[x]);
                obj.put('Bunching', bunchingList[x]);
                obj.put('Pack Rate', prateList[x]);
                obj.put(varietyList[x],prateList[x]);
               
                system.debug('boxSpecification1===========================================>'+boxSpecification);
                if(boxSpecification.get(parameters.get(ORDERID_PARAM))==null)
                {
                    boxSpecification.put(parameters.get(ORDERID_PARAM), new list<Object>());
                }
                boxSpecification.get(parameters.get(ORDERID_PARAM)).add(obj);
                system.debug('boxSpecification2===========================================>'+boxSpecification);
                boxDetails += '<strong>Reference: </strong>'+prod.orderProdId +' <br/>';
                prod.variety = varietyList[x];
                boxDetails += '<strong>Variety: </strong>'+prod.variety +' <br/>';
                prod.bunching = bunchingList[x];
                boxDetails += '<strong>Bunching: </strong>'+prod.bunching +'<br/>';
                prod.packRate = prateList[x];
                boxDetails += '<strong>Pack Rate: </strong> '+prod.packRate +'<br/><br/>';
                prod.length = lengthList[x];
                prod.quantity = qtyList[x];
               	String pkRateXValue = prateList[x];
                if(String.isNotBlank(pkRateXValue))
                {sumPckRate += Decimal.valueOf(prateList[x]);}
                
                products.add(prod);
            }
            sumPackRate = sumPckRate;
            
        }
        catch(Exception e) 
        {
            system.debug('message---->' + e.getMessage() + e.getCause() + e.getLineNumber());
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'ERROR PARSING QR CODE :  '+ e.getMessage()));
            isError = 1;
            errorMsg  = 'ERROR PARSING QR CODE :  '+ e.getMessage();
            
            return;
        }
        
    }
    
    
    
    public PageReference newScanCheckIn_HW() 
    {
        errorMsg = 'Scan Box Label to proceed...';
        isError = 2;
        
        
        return Page.ExportStoreCheckIn_scan_HW;
    }
    
    
    
    public PageReference newScanCheckOut_HW() 
    {
        errorMsg = 'Scan Box Label to proceed...';
        isError = 2;
        
        
        return Page.ExportStoreCheckOut_scan_HW;
    }
    public void newScanCheckOut()
    {
        
    }
    public void newScanCheckIn()
    {
        
    }
    public void displayQRCodeCheckIn()
    {
        
    }
    public void displayQRCodeCheckOut()
    {
        
    }
    
    
 
    public integer saveStockIn() 
    {
        
        Savepoint sp = Database.setSavepoint();
        
        try 
        {
            String  userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
            String consigNo = [Select Consignment_Number__c From Order__c Where Id =: orderId].Consignment_Number__c;
            //Id opportunityId = [Select Id,Opportunity__c FROM Order__c WHERE Id =:orderId].Opportunity__c;
            Id wareHouseId = [SELECT Id FROM Warehouse__c WHERE Farm__c = :userFarm AND Type__c = 'Export Store' LIMIT 1].Id;
            Id invId;
            Map<Id,List<String>>ordProdBuckets = New Map<Id, List<String>>();
            Map<Id, Integer> ordProdPK = New Map<Id, Integer>();
            
            Stock_In__c stockIn = new Stock_In__c();
            
            List<Inventory__c> inventories  = [SELECT Id FROM Inventory__c  
                                               WHERE Warehouse__c = :wareHouseId
                                               AND Farm__c = :userFarm
                                               AND Type__c  = 'Export Store'];
            
            
            if (inventories.isEmpty())
            {
                
                Inventory__c inv = new Inventory__c();
                inv.Type__c = 'Export Store';
                inv.Warehouse__c = wareHouseId;
                inv.Farm__c = userFarm;
                
                insert inv;
                
                invId = inv.Id;
                
            }
            else
            {
                invId = inventories[0].Id;
            }
            /*Map<String,String> uniqueParameters = new Map<String,String>();
            System.PageReference pageReference = new System.PageReference('/?' + shortQRCode);
            uniqueParameters = pageReference.getParameters();
            system.debug('====================================================>shortQRCode'+shortQRCode);*/
            String boxSpecs = JSON.Serialize(boxSpecification);
            stockIn.Export_QR__c  = shortenedQR;
            stockIn.Farm__c =  userFarm;
            stockIn.Inventory__c = invId;
            stockIn.Customer__c = AccountId;
            stockIn.Quantity__c = 1;
            stockIn.Order__c = orderId;
            stockIn.Type__c = 'Export Box';  
            stockIn.isStocked_In__c = true;
            Decimal totalPackRate = 0;
            /*for(String orderId:boxSpecification.keySet())
            {
				list<object> records =  boxSpecification.get(orderId); 
                if(records.size()>0)
                {
                    for(Object obj:records)
                    {
                        map<String,Object> objectRecords = (map<String,Object>)obj;
                        if((String)objectRecords.get('Pack Rate')!=null)
                        {
                            totalPackRate += Decimal.valueOf((String)objectRecords.get('Pack Rate'));
                        }
                    }
                }
            }*/
            system.debug('boxSpecificationSerialize=======================================================>'+boxSpecification);
            stockIn.Box_Specification__c = JSON.Serialize(boxSpecification);
            stockIn.Box_Details__c = boxDetails;
            stockIn.Unique_Identifier__c = shortenedQR;
            stockIn.Consignment_No__c = consignmentNumber;
            stockIn.Total_Pack_Rate__c = sumPackRate;
            
            Database.SaveResult saveStocks = Database.insert(stockIn,Stock_In__c.Unique_Identifier__c);
            
            
            Set<String> productsIds = new Set<String>();
            system.debug('products=========================>'+products);
            for (productWrapper prod : products)
            {
                productsIds.add(prod.orderProdId);
            }
            
            //update order product
            List<Order_Product__c > orderProducts = [SELECT Id, Name,Pack_rates__c,Processing_Status__c,Productid__c, Product__c, Scanned_Bunches__c,Farm_Quantity__c  FROM Order_Product__c 
                                                     WHERE  order__c = :orderId
                                                     AND Farm__c =:userFarm 
                                                     AND (Id in : productsIds OR Number_Of_Boxes__c IN:productsIds)];
            
            System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPP 111111111111111111111111 orderProducts: '+orderProducts);
            Set<Order_Product__c>orderProdSet = New Set<Order_Product__c>();
            Map<Id, Order_Product__c> ordProdMap = New Map<Id,Order_Product__c>(); 
            List<Stock_Out__c > stockoutToUpdate = new List<Stock_Out__c >();
            Map<Id, Id> productIdToInventoryMap = new Map<Id, Id>();
            Map<Id, list<Stock_In__c>> inventoryToStockinMap = new Map<Id, list<Stock_In__c>>();
            Set<id> productIds = new Set<id>();
            Set<id> inventoryIds = new Set<id>();
            Set<id> orderProdIds = New Set<id>();
            system.debug('Queried Order Products' + orderProducts);
            for (Order_Product__c orderProduct :orderProducts)
            {
                orderProduct.Processing_Status__c = 'Awaiting Delivery';
                //create stock out of packhouse
                system.debug('testttt' + orderProduct.Productid__c);
                productIds.add(orderProduct.Productid__c);
                ordProdPK.put(orderProduct.Id, Integer.valueOf(orderProduct.Pack_rates__c));
                orderProdIds.add(orderProduct.Id);
            }
            
            
            List<Inventory__c> packHouseInventories  = [SELECT Id, Name, Product__c FROM Inventory__c  
                                                        WHERE Farm__c = :userFarm
                                                        AND Product__c IN: productIds
                                                        AND Type__c  = 'Pack House'];
            
            System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPP 111111111111111111111111: '+packHouseInventories);
            
            for(Inventory__c inv: packHouseInventories)
            {
                if(inv.Product__c != null)
                {
                    productIdToInventoryMap.put(inv.Product__c, inv.id);
                    inventoryIds.add(inv.id);
                }                            
            }
            System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPP 222222222222222222222222222: '+productIdToInventoryMap);
            System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPP 222222222222222222222222222 inventoryIds : '+inventoryIds.size());
            
            for(Stock_In__c  PackHousestockIn : [SELECT Id, Product__c ,Order_Product__c, Inventory__c, Greenhouse__c, Remaining_Allocated_Quantity__c, Flower_Variety__c, Quantity__c, Bucket_Id__c
                                                 FROM Stock_In__c 
                                                 WHERE Remaining_Allocated_Quantity__c  > 0 
                                                 and Inventory__c IN: inventoryIds
                                                 and Order_Product__c IN: orderProdIds
                                                 order BY Remaining_Allocated_Quantity__c ASC])
            {
                if(inventoryToStockinMap.get(PackHousestockIn.Inventory__c) == null)
                {
                    inventoryToStockinMap.put(PackHousestockIn.Inventory__c, new list<Stock_In__c>());
                }
                inventoryToStockinMap.get(PackHousestockIn.Inventory__c).add(PackHousestockIn);
                
                //populate the order product buckets map
                /*if(ordProdBuckets.get(PackHousestockIn.Order_Product__c) == null)
                {
                ordProdBuckets.put(PackHousestockIn.Order_Product__c, new list<String>());
                }
                ordProdBuckets.get(PackHousestockIn.Order_Product__c).add(PackHousestockIn.Bucket_Id__c);*/
            }
            
            System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPP 33333333333333333333333333333: '+inventoryToStockinMap);
            
            System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPP 222222222222222222222222222 productIdToInventoryMap: '+productIdToInventoryMap);
            
            for (Order_Product__c orderProduct :orderProducts)
            {
                System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPP 222222 orderProduct : '+orderProduct);
                //get packhouse inventory
                Id packHouseinvId;
                System.debug('packHouseInventories ==>'+packHouseInventories);
                if (productIdToInventoryMap.containsKey(orderProduct.Productid__c))
                {
                    packHouseinvId = productIdToInventoryMap.get(orderProduct.Productid__c);
                    
                }
                else
                {
                    System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPP 222222 error : '+orderProduct.Productid__c);
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Packhouse Inventory not found!'));
                    errorMsg = 'Packhouse Inventory not found!';
                    isError = 1;
                    Database.rollback(sp);
                    return null;
                }
                
                
                //Query pack house stock in 
               // Decimal scanQty;
               // Decimal stckQty = 0;
                /*
                 * if(inventoryToStockinMap.containskey(packHouseinvId))
                {
                    for (Stock_In__c  PackHousestockIn : inventoryToStockinMap.get(packHouseinvId))
                    {
                        System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPP 444444444444444444444444444444444444444: '+PackHousestockIn);
                        
                        Decimal farmQuantity = orderProduct.Farm_Quantity__c;
                        Decimal packRate = orderProduct.Pack_rates__c;
                        
                        
                        //if (orderProduct.Scanned_Bunches__c == null || orderProduct.Scanned_Bunches__c == 0)
                       // {
                     //       scanQty = 0;
                            
                     //   }
                      //  system.debug('Scan Qty------------------------------111' + scanQty);
                     //   if(scanQty < farmQuantity)
                      //  {
                          //  system.debug('Scan Qty------------------------------222' + scanQty);
                        //    if(stckQty < packRate)
                         //   {
                              //  system.debug('Scan Qty------------------------------333' + scanQty);
                                Stock_Out__c stockOutPackHouse = New Stock_Out__c();
                                stockOutPackHouse.Farm__c =  userFarm;
                                stockOutPackHouse.Inventory__c = PackHousestockIn.Inventory__c;
                                stockOutPackHouse.Product__c = PackHousestockIn.Product__c;
                                stockOutPackHouse.Flower_Variety__c = PackHousestockIn.Flower_Variety__c;
                                stockOutPackHouse.Quantity__c = packRate
                                stockOutPackHouse.Stock_In__c  =  PackHousestockIn.Id;
                                stockOutPackHouse.Type__c = 'Regular';
                                stockOutPackHouse.Greenhouse__c = PackHousestockIn.Greenhouse__c;
                                stockoutToUpdate.add(stockOutPackHouse);
                            //    stckQty = PackHousestockIn.Quantity__c;
                              //  scanQty = scanQty + PackHousestockIn.Quantity__c;
                         //   }
                  //      }
                        orderProduct.Scanned_Bunches__c = scanQty;
                        ordProdMap.put(orderProduct.Id, orderProduct);
                        //orderProdSet.add(orderProduct);
                    } 
                }*/
                
            }
            
            Map<Id, Stock_Out__c> idTostockout = new Map<Id, Stock_Out__c>();
            
                
            for(Stock_in__c PackHousestockIn:[SELECT Id,Inventory__c,Order_product__r.Pack_rates__c, Order_product__c, Product__c,
                                              Flower_Variety__c,Greenhouse__c,Quantity__c FROM Stock_in__c 
                                              where Order_product__c IN:stockedInProds  ]) 
                {
                Stock_Out__c stockOutPackHouse = New Stock_Out__c();
                stockOutPackHouse.Farm__c =  userFarm;
                stockOutPackHouse.Inventory__c = PackHousestockIn.Inventory__c;
                stockOutPackHouse.Product__c = PackHousestockIn.Product__c;
                stockOutPackHouse.Flower_Variety__c = PackHousestockIn.Flower_Variety__c;
                stockOutPackHouse.Quantity__c = PackHousestockIn.Order_product__r.Pack_rates__c;
                stockOutPackHouse.Stock_In__c  =  PackHousestockIn.Id;
                stockOutPackHouse.Type__c = 'Regular';
                stockOutPackHouse.Greenhouse__c = PackHousestockIn.Greenhouse__c;
                    idTostockout.put(PackHousestockIn.Order_product__c,stockOutPackHouse );
                    System.debug(stockOutPackHouse);
                    
                }
                        
         
            if(!idTostockout.values().isEmpty())
            {
                insert idTostockout.values();  
            }
            
            system.debug('Packhouse Stock Out11----------------------------------------------------' + orderProdSet + ' ---Size' + orderProdSet.size() );
            if(!ordProdMap.isEmpty())
            {
                List<Order_Product__c> newProdList = New List<Order_Product__c>();
                /*system.debug('Packhouse Stock Out----------------------------------------------------' + orderProdSet + ' ---Size' + orderProdSet.size() );
                newProdList.addAll(orderProdSet);
                system.debug('Packhouse Stock Out List----------------------------------------------------'+ newProdList + ' ----Size' + newProdList.size());*/
                For(Id ordId: ordProdMap.keySet())
                {
                    newProdList.add(ordProdMap.get(ordId));
                }
                update newProdList;
            }
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Box checked into Export Store successfully!'));
            
            errorMsg = 'Box checked into Export Store successfully!';
            isError = 2;
            
        } 
        catch(dmlexception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            
            errorMsg = e.getMessage();
            isError = 1;
            Database.rollback(sp);
            return isError;
        }
        
        return isError;
    }
    
    
    public integer  saveStockOut() 
    {
        
        Savepoint sp = Database.setSavepoint();
        
        try 
        {
            String  userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
            String consigNo = [Select Consignment_Number__c From Order__c Where Id =: orderId].Consignment_Number__c;
            Id wareHouseId = [SELECT Id FROM Warehouse__c WHERE Farm__c = :userFarm AND Type__c = 'Export Store' LIMIT 1].Id;
            Id invId;
            
            Stock_Out__c stockOut = new Stock_Out__c();
            
            List<Inventory__c> inventories  = [SELECT Id FROM Inventory__c  
                                               WHERE Warehouse__c = :wareHouseId
                                               AND Farm__c = :userFarm
                                               AND Type__c  = 'Export Store'];
            
            
            if (inventories.isEmpty())
            {
                
                Inventory__c inv = new Inventory__c();
                inv.Type__c = 'Export Store';
                inv.Warehouse__c = wareHouseId;
                inv.Farm__c = userFarm;
                
                insert inv;
                
                invId = inv.Id;
                
            }
            else
            {
                invId = inventories[0].Id;
            }
            Stock_In__c stockIn = [SELECT Id from Stock_In__c  
                                   where Farm__c = :userFarm 
                                   AND Inventory__c =:invId
                                   AND Customer__c =:AccountId
                                   AND Order__c  = :orderId
                                   AND isStocked_In__c = true
                                   LIMIT 1];
            if (stockIn == null)
            {
                 	ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'This box has already been stocked out. Please select another box.'));
            
                    errorMsg ='This box has already been stocked out. Please select another box.';
                    isError = 1;
                    Database.rollback(sp);
                    return isError;
                    
            }
            stockIn.isStocked_In__c = false;
            
            update stockIn;
            stockOut.Export_QR__c  = shortenedQR; 
            stockOut.Farm__c =  userFarm;
            stockOut.Inventory__c = invId;
            stockOut.Customer__c = AccountId;
            stockOut.Quantity__c = 1;
            stockOut.Stock_In__c  =  stockIn.Id;
            stockOut.Order__c = orderId;
            stockOut.isStocked_Out__c = true;
            stockOut.Type__c = 'Export Box';  
            system.debug('boxSpecificationSerialize============================================>'+JSON.Serialize(boxSpecification));
            stockOut.Box_Specification__c = JSON.Serialize(boxSpecification);
            stockOut.Box_Details__c = boxDetails;
            stockOut.Consignment_No__c = string.valueOf(consigNo);
            stockOut.Unique_Identifier__c=shortenedQR;
            
            Database.insert(stockOut, Stock_Out__c.Unique_Identifier__c);
            
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Box checked out of Export Store successfully!'));
            isError = 2;
            errorMsg  ='Box checked out of Export Store successfully!';
            
            //update order product
            //
            
            Set<String> productsName = new Set<String>();
            for (productWrapper prod : products)
            {
                productsName.add(prod.variety);
                
            }
            
            
            //update order product
            List<Order_Product__c > orderProducts = [SELECT Id, Name, Productid__c ,  Pack_rates__c , Processing_Status__c  FROM Order_Product__c 
                                                     WHERE  order__c = :orderId
                                                     AND Farm__c =:userFarm 
                                                     AND Name in : productsName];
            
            
            
            for (Order_Product__c orderProduct :orderProducts)
            {
                orderProduct.Processing_Status__c = 'Dispatched';
                
                
            }
            
            update orderProducts;
            
            
            
        } 
        catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            Database.rollback(sp);
            isError = 1;
            errorMsg  = e.getMessage();
            
            return isError;
        }
        
          return isError;
        
    }
    
    public Class productWrapper
    {
        public String orderProdId {get;set;}
        public String variety {get;set;}
        public String bunching {get;set;}
        public String packRate{get;set;}
        public String length{get;set;}
        public String quantity{get;set;}
        
        public productWrapper ()
        {
        }
    }
    
    public static String createQrString(String qrCode)
    {
        //qrImageUrl   CN=NoValue&OP=a070E000002i879QAA5P00S6a070E000002i8JzQAI&
        String productSeparator = '5P00S6';
        SYstem.debug('PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP yyy qrCode '+qrCode);
        
        System.PageReference pageReference = new System.PageReference('/?' + qrCode);
        Map<String,String> parameters = pageReference.getParameters();
        String productString = parameters.get('OP');
        
        SYstem.debug('PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP productString '+productString);
        
        List<String> orderProductIdList = productString.split(productSeparator);
        SYstem.debug('PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP 11111111111111 '+orderProductIdList);
        
        String myString = '';
        
        if(!orderProductIdList.isEmpty())
        {
            
            myString = generatePdfParameters(orderProductIdList);
            SYstem.debug('PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP 222222222222222222222222 '+myString);
        }
        
        return myString;
    }
    
    public static String generatePdfParameters(List<String> orderProductList)
    {
        String url = '';
        System.debug('OOOOOOOOOOOOOOOOOOOOOO generatePdfParameters  '+orderProductList);
        
        
        Set<String> resultIds = new Set<String>();
        
        
        if(!orderProductList.isEmpty())
        {
            resultIds.addall(orderProductList);
        }
        SYstem.debug('PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP 33333333333333333333 '+resultIds);
        
        String ACCOUNTNAME_PARAM ='ACC';
        String SHIPPING_PARAM  ='S';
        String DDATE_PARAM  ='DD';
        String CONSIGNMENTNUMBER_PARAM  ='CN';
        String VARIETY_PARAM  = 'V';
        String ORDERPRODUCT_PARAM  ='OP';
        String BUNCHING_PARAM  ='B';
        String PRATE_PARAM  ='PR';
        String BOXNO_PARAM  ='BNO';  
        String MIXRAINBWBOXNO_PARAM  ='MRBNO';
        String TOTALBOXES_PARAM  ='TB';
        String ACCOUNTID_PARAM  ='ACCID';
        String ORDERID_PARAM  ='OID';
        String DeliveryDetails_PARAM = 'VD';
        String TOTALPACKRATE_PARAM = 'TPR';
        
        String TOTALSTEMS_PARAM  ='TS';
        String FARM_PARAM  ='FARM';
        String LENGTH_PARAM  ='LEN';
        String ORDERTYPE_PARAM  ='OTYPE';
        String productSeparator = '5P00S6';
        String defaultValue = 'NoValue';
        
        
        String ACCOUNTNAME_VALUE = defaultValue;
        String SHIPPING_VALUE  = defaultValue;
        String DDATE_VALUE  = defaultValue;
        String CONSIGNMENTNUMBER_VALUE = defaultValue;
        String ORDERPRODUCT_VALUE  =defaultValue;
        String VARIETY_VALUE  = defaultValue;
        String BUNCHING_VALUE  = defaultValue;
        String PRATE_VALUE  = defaultValue;
        String BOXNO_VALUE  = String.valueOf(1);
        String MIXRAINBWBOXNO_VALUE  = String.valueOf(1);
        String TOTALBOXES_VALUE = String.valueOf(1);
        String ACCOUNTID_VALUE  = defaultValue;
        String ORDERID_VALUE  = defaultValue;
        String DeliveryDetails_VALUE = defaultValue;
        
        String TOTALSTEMS_VALUE  =defaultValue;
        String FARM_VALUE  =defaultValue;
        String LENGTH_VALUE  =defaultValue;
        String ORDERTYPE_VALUE  =defaultValue;
        
        String productIdString = '';
        String varietyString = '';
        String bunchingString = '';
        String pRateString = '';
        String pLengthString = '';
        String pQtyString = '';
        String deliveryDetails = '';
        
        String SUBACCOUNT_PARAM = 'SUBACC';
        String MIXEDTYPE_PARAM = 'MXTYP';
        
        String SUBACCOUNT_VALUE = '';
        String MIXEDTYPE_VALUE = '';
        
        Decimal totalboxes = 0;
        Decimal totalStems = 0;
        List<Order_Product__c> myList = [SELECT  Id, Name, Boxes__c, Farm__c, Order__r.Additional_Delivery_Information__c, Quantity__c, Number_Of_Boxes__c,Number_Of_Boxes__r.Boxes__c,Number_Of_Boxes__r.Box_Number__c, Order__r.Delivery_Date__c,
                                         Flower_Variety__r.Flower_Length__c,  Length__c, Order__r.Type__c, Order__r.Account__r.Name, Order__r.Account__r.Id, Order__r.Consignment_Number__c, 
                                         Order__r.Account__r.ShippingAddress,  Order__c, Productid__c,  Bunching__c,  Pack_rates__c, Mix_Box_No__c, Order__r.Account__c,isMixed__c,isRainbow__c  
                                         FROM Order_Product__c
                                         WHERE Id IN: resultIds OR Number_Of_Boxes__c IN:resultIds ]; 
        
        Decimal totalsolid=0;
        Decimal StemQty = 0;
        list<String> ConsignmentNumbers = new list<String>();
        for(Order_Product__c ordprod: myList)
        {
            totalsolid = totalsolid + (ordprod.Boxes__c !=null ? ordprod.Boxes__c : 0); 
            StemQty = StemQty + (ordprod.Pack_rates__c !=null ? ordprod.Pack_rates__c : 0);
            
            if(String.isNotBlank(ordprod.Order__r.Consignment_Number__c))
            {
                ConsignmentNumbers.add(ordprod.Order__r.Consignment_Number__c);
            }
            
        }
        
        
        if(!myList.isEmpty())
        {
            
            if(myList.get(0).Order__r.Account__r.ShippingAddress != null)
            {
                Address shippingAdress = myList.get(0).Order__r.Account__r.ShippingAddress;
                String sAddress = shippingAdress.Street == null ? ' ': shippingAdress.Street+',' ;
                sAddress +=   shippingAdress.State == null ? ' ': shippingAdress.State+',' ;
                sAddress +=   shippingAdress.city == null ? ' ': shippingAdress.city+',' ;
                sAddress +=  shippingAdress.PostalCode == null ? ' ': shippingAdress.PostalCode+',' ;
                sAddress +=  shippingAdress.Country == null ? ' ': shippingAdress.Country;
                
                
                SHIPPING_VALUE = sAddress;
            } 
            if(myList[0].Number_Of_Boxes__c!=null)
            {
                MIXRAINBWBOXNO_VALUE =  String.valueOf(myList[0].Number_Of_Boxes__r.Box_Number__c);
            }
            if(myList[0].Order__r.Delivery_Date__c != null)
            {
                Date deliveryDate = myList[0].Order__r.Delivery_Date__c;
                String ddate = deliveryDate.format().replace('/', '-');
                DDATE_VALUE = ddate;
            }
            
            ACCOUNTNAME_VALUE = (myList[0].Order__r.Account__r.Name == null) ? defaultValue: myList.get(0).Order__r.Account__r.Name; 
            CONSIGNMENTNUMBER_VALUE = String.isBlank(myList.get(0).Order__r.Consignment_Number__c)  ? defaultValue: myList.get(0).Order__r.Consignment_Number__c; 
            ACCOUNTID_VALUE = (myList[0].Order__r.Account__r.Id == null) ? defaultValue: myList[0].Order__r.Account__r.Id; 
            ORDERID_VALUE = (myList[0].Order__c == null) ? defaultValue: myList[0].Order__c; 
            BOXNO_VALUE = (myList[0].Mix_Box_No__c == null) ? String.valueOf(1): myList[0].Mix_Box_No__c; 
            ORDERTYPE_VALUE  = (myList[0].Order__r.Type__c == null) ? defaultValue: myList[0].isRainbow__c ? 'Rainbow':  myList[0].isMixed__c ? 'Mixed boxes' :defaultValue ;
            
            System.debug('OOOOOOOOOOOOOOOOOOOOOO BOXNO_VALUE 0 '+BOXNO_VALUE + ' Field: '+myList[0].Mix_Box_No__c);
            
            set<String> setNumberOfboxes = new set<String>();
            for(integer x=0; x<myList.size(); x++)
            { 
                String productIdValue = (myList[x].Id == null) ? defaultValue: myList[x].Id;  
                String productVarietyValue = (myList[x].Name == null) ? defaultValue: myList[x].Name; 
                String productBunchingValue = (myList[x].Bunching__c == null) ? defaultValue: String.ValueOf(myList[x].Bunching__c); 
                String productPRateValue = (myList[x].Pack_rates__c == null) ? defaultValue: String.ValueOf(myList[x].Pack_rates__c); 
                String productLengthValue =  (myList[x].Flower_Variety__r.Flower_Length__c == null) ? defaultValue: String.ValueOf(myList[x].Flower_Variety__r.Flower_Length__c);
                String productQtyValue =  (myList[x].Quantity__c == null) ? defaultValue: String.ValueOf(myList[x].Quantity__c); 
                system.debug('Box number ==========================>'+myList[x].Number_Of_Boxes__r.Boxes__c);
                TOTALBOXES_VALUE =(myList[x].Boxes__c == null && myList[x].Number_Of_Boxes__r.Boxes__c == null) ?  String.valueOf(1): myList[x].Number_Of_Boxes__r.Boxes__c != null ? String.valueOf(myList[x].Number_Of_Boxes__r.Boxes__c):String.ValueOf(myList[x].Boxes__c);
                FARM_VALUE  =(myList[x].Farm__c == null) ?  defaultValue: myList[x].Farm__c;
                String orderDeliveryValue = (myList[x].Order__r.Additional_Delivery_Information__c == null) ? defaultValue: myList[x].Order__r.Additional_Delivery_Information__c; 
                system.debug('Additional Delivery Information: ' + orderDeliveryValue);
                
                if(x==0 && myList.size() ==1)
                {
                    productIdString = productIdValue;
                    varietyString = productVarietyValue;
                    bunchingString = productBunchingValue;
                    pRateString = productPRateValue;
                    pLengthString = productLengthValue; 
                    pQtyString = productQtyValue;
                    deliveryDetails = orderDeliveryValue;
                }
                else
                {
                    //productIdString += productSeparator+productIdValue;
                    if(myList[x].Number_Of_Boxes__c!=null)
                    {
                        setNumberOfboxes.add(myList[x].Number_Of_Boxes__c);
                    }
                    varietyString += productSeparator+productVarietyValue;
                    bunchingString += productSeparator+productBunchingValue;
                    pRateString += productSeparator+productPRateValue;
                    pLengthString += productSeparator+productLengthValue;
                    pQtyString += productSeparator+productQtyValue;
                    deliveryDetails += productSeparator+orderDeliveryValue;
                    System.debug('OOOOOOOOOOOOOOOOOOOOOO Index ' +x + ' varietyString  '+varietyString);
                }
            }
            if(setNumberOfboxes.size()>0)
            { 
                List<String> numbxList = new List<String>();
                numbxList.addAll((Set<String>)JSON.deserialize(JSON.serialize(setNumberOfboxes), Set<String>.class));
                String rmString = String.join(numbxList, productSeparator);
                productIdString = rmString;
            }
            System.debug('OOOOOOOOOOOOOOOOOOOOOO TOTALBOXES_VALUE 0 '+TOTALBOXES_VALUE + ' Field: '+String.ValueOf(myList.size()));
            ORDERPRODUCT_VALUE = productIdString;
            VARIETY_VALUE  = varietyString;
            BUNCHING_VALUE  = bunchingString;
            PRATE_VALUE  = pRateString;
            LENGTH_VALUE = pLengthString;
            TOTALSTEMS_VALUE = pQtyString;
            DeliveryDetails_VALUE = deliveryDetails;
        }
        
        SUBACCOUNT_VALUE = 'Test';
        MIXEDTYPE_VALUE = 'Test';
        url = '&'+ACCOUNTNAME_PARAM+'='+ACCOUNTNAME_VALUE+ '&';
        url +=SHIPPING_PARAM+'='+SHIPPING_VALUE+ '&';
        url +=DDATE_PARAM+'='+DDATE_VALUE+ '&';
        url +=CONSIGNMENTNUMBER_PARAM+'='+CONSIGNMENTNUMBER_VALUE+ '&'; 
        url +=BOXNO_PARAM+'='+BOXNO_VALUE+ '&';
        url +=TOTALBOXES_PARAM+'='+TOTALBOXES_VALUE+ '&';
        url +=ORDERPRODUCT_PARAM+'='+ORDERPRODUCT_VALUE+ '&';
        url +=VARIETY_PARAM+'='+VARIETY_VALUE+ '&';
        url +=BUNCHING_PARAM+'='+BUNCHING_VALUE+ '&';
        url +=PRATE_PARAM+'='+PRATE_VALUE+ '&';
        url +=ACCOUNTID_PARAM+'='+ACCOUNTID_VALUE+ '&';
        url +=ORDERID_PARAM+'='+ORDERID_VALUE+ '&';
        
        url +=TOTALSTEMS_PARAM+'='+TOTALSTEMS_VALUE+ '&';
        url +=FARM_PARAM+'='+FARM_VALUE+ '&';
        url +=LENGTH_PARAM+'='+LENGTH_VALUE+ '&';
        url +=ORDERTYPE_PARAM+'='+ORDERTYPE_VALUE+ '&';
        url +=TOTALPACKRATE_PARAM+'='+String.valueOf(StemQty)+'&';
        url +=MIXRAINBWBOXNO_PARAM+'='+MIXRAINBWBOXNO_VALUE+'&';
        url += SUBACCOUNT_PARAM+'='+SUBACCOUNT_PARAM+'&';
        url += MIXEDTYPE_PARAM+'='+MIXEDTYPE_VALUE;
        
        System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP   URL '+url);
        
        //String myBase64String = EncodingUtil.base64Encode(Blob.valueof(url)); 
        
        //System.debug('MMMMMMMMMMMMM   URL '+myBase64String);
        
        //String encoded = EncodingUtil.urlEncode(url, 'UTF-8');        
        
        return url;
        
    }
}