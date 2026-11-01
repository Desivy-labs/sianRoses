/**
 * Created by USER PC on 8/11/2023.
 */

public with sharing class StockAvailabilityPerFarmEmailAlert implements  Schedulable{
 


    public static void getStockAvailabiltyPerFarm(){

        Decimal MaasaiTotalsCurrentStock=0;
        Decimal SololoTotalsCurrentStock=0;
        Decimal AgrifloraTotalsCurrentStock=0;
        Decimal EquatorTotalsCurrentStock=0;
        Decimal MaasaiTotalsFarmConfiremd=0;
        Decimal SololoTotalsFarmConfiremd=0;
        Decimal AgrifloraTotalsFarmConfiremd=0;
        Decimal EquatorTotalsFarmConfiremd=0;

        Map<String,List<StockAvailabilitySummary.WrapStockAvailabilitySummary>> wrapStockClassificationMap=new Map<String, List<StockAvailabilitySummary.WrapStockAvailabilitySummary>>();
        List<String> allFarms=new List<String>{
                'Maasai','Sololo','Agriflora','Equator'
        };

        for (String farm:allFarms){
            List<StockAvailabilitySummary.WrapStockAvailabilitySummary> wrapStockClassificationList=StockAvailabilitySummary.getStockAvailabilitySummary(String.valueOf(Date.today().addDays(1)),farm,'','',false);
            wrapStockClassificationMap.put(farm,wrapStockClassificationList);
        }


        list<String> emailAddress = new list<String>();
        emailAddress.add(System.Label.StockAvailabityEmail);
        List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
        for(String perFarm:wrapStockClassificationMap.keySet()){

            String subject = 'Daily Stock Availability Per Farm Report';
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setSubject(subject);

            string msg='Dear Team, <br />'+
                    'The following are the daily  stock availability for '+perFarm+'.';
            msg += '<table border="1"><thead><tr><th>Variety</th><th>Current Stock Quantity</th><th>Farm Confirmed Quantity</th></tr></thead><tbody>';
            List<StockAvailabilitySummary.WrapStockAvailabilitySummary> wrapDisplayDetailsListingPerFarm=wrapStockClassificationMap.get(perFarm);
            for (StockAvailabilitySummary.WrapStockAvailabilitySummary wrapStockClassificationsDetails:wrapDisplayDetailsListingPerFarm){




                msg += '<tr><td>'+wrapStockClassificationsDetails.FlowerName+'</td><td>'+wrapStockClassificationsDetails.StockQuantity+'</td><td>'+wrapStockClassificationsDetails.confirmedQuantity+'</td></tr>';


                if (perFarm == 'Maasai') {

                        MaasaiTotalsFarmConfiremd+=wrapStockClassificationsDetails.confirmedQuantity;
                        MaasaiTotalsCurrentStock+=wrapStockClassificationsDetails.StockQuantity;


                    }
                    if (perFarm == 'Sololo') {

                        SololoTotalsFarmConfiremd+=wrapStockClassificationsDetails.confirmedQuantity;
                        SololoTotalsCurrentStock+=wrapStockClassificationsDetails.StockQuantity;
                    }
                    if (perFarm == 'Agriflora') {

                        AgrifloraTotalsFarmConfiremd+=wrapStockClassificationsDetails.confirmedQuantity;
                        AgrifloraTotalsCurrentStock+=wrapStockClassificationsDetails.StockQuantity;
                    }
                    if (perFarm == 'Equator') {

                        EquatorTotalsFarmConfiremd+=wrapStockClassificationsDetails.confirmedQuantity;
                        EquatorTotalsCurrentStock+=wrapStockClassificationsDetails.StockQuantity;
                    }




            }

            if (perFarm == 'Maasai') {
                msg += '<tr><td><strong>Totals</strong></td><td>'+MaasaiTotalsCurrentStock+'</td><td>'+MaasaiTotalsFarmConfiremd+'</td></tr>';

            }
            if (perFarm == 'Sololo') {
                msg += '<tr><td><strong>Totals</strong></td><td>'+SololoTotalsCurrentStock+'</td><td>'+SololoTotalsFarmConfiremd+'</td></tr>';
            }
            if (perFarm == 'Agriflora') {
                msg += '<tr><td><strong>Totals</strong></td><td>'+AgrifloraTotalsCurrentStock+'</td><td>'+AgrifloraTotalsFarmConfiremd+'</td></tr>';
            }
            if (perFarm == 'Equator') {
                msg += '<tr><td><strong>Totals</strong></td><td>'+EquatorTotalsCurrentStock+'</td><td>'+EquatorTotalsFarmConfiremd+'</td></tr>';
            }
            msg += '</tbody></table>';




            mail.setHtmlBody(msg);
            mail.setToAddresses(emailAddress);
            allmsg.add(mail);

        }
        if(allmsg.size()>0)
        {
            // EMAIL_DISABLED
            if(false) {
            Messaging.sendEmail(allmsg,true);
            }
        }



    }

    public void execute(SchedulableContext context) {
        getStockAvailabiltyPerFarm();
    }
}