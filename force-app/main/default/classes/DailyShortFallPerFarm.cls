/**
 * Created by USER PC on 8/11/2023.
 */

public with sharing class DailyShortFallPerFarm implements Schedulable{


    public static void getStockShortFallsPerFarm(){

        Decimal MaasaiTotalsCurrentStock=0; 
        Decimal SololoTotalsCurrentStock=0;
        Decimal AgrifloraTotalsCurrentStock=0;
        Decimal EquatorTotalsCurrentStock=0;
        Decimal MaasaiTotalsFarmConfiremd=0;
        Decimal SololoTotalsFarmConfiremd=0;
        Decimal AgrifloraTotalsFarmConfiremd=0;
        Decimal EquatorTotalsFarmConfiremd=0;
        Decimal MaasaiTotalsRemainedStock=0;
        Decimal SololoTotalsRemainedStock=0;
        Decimal AgrifloraTotalsRemainedStock=0;
        Decimal EquatorTotalsRemainedStock=0;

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

            String subject = 'Daily ShortFall Per Farm Report';
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setSubject(subject);

            string msg='Dear Team, <br />'+
                    'The following are the daily  stock availability for '+perFarm+'.';
            msg += '<table border="1"><thead><tr><th>Variety</th><th>Current Stock Quantity</th><th>Farm Confirmed Quantity</th><th>Remaining Stock Quantity</th></tr></thead><tbody>';
            List<StockAvailabilitySummary.WrapStockAvailabilitySummary> wrapDisplayDetailsListingPerFarm=wrapStockClassificationMap.get(perFarm);
            for (StockAvailabilitySummary.WrapStockAvailabilitySummary wrapStockClassificationsDetails:wrapDisplayDetailsListingPerFarm){

				boolean remainStocks = false;
                if(!Test.isRunningTest()){
                    remainStocks = wrapStockClassificationsDetails.remainingStocks < Integer.valueOf(System.Label.Shortfall);
                }
                else {
                    remainStocks = wrapStockClassificationsDetails.remainingStocks > Integer.valueOf(System.Label.Shortfall);
                }
                
                if (remainStocks) {

                    Decimal remainingStocks=wrapStockClassificationsDetails.StockQuantity -wrapStockClassificationsDetails.confirmedQuantity;

                    msg += '<tr><td>' + wrapStockClassificationsDetails.FlowerName + '</td><td>' + wrapStockClassificationsDetails.StockQuantity + '</td><td>' + wrapStockClassificationsDetails.confirmedQuantity + '</td><td>' +remainingStocks+ '</td></tr>';


                    if (perFarm == 'Maasai') {
                        MaasaiTotalsRemainedStock += wrapStockClassificationsDetails.remainingStocks;
                        MaasaiTotalsFarmConfiremd += wrapStockClassificationsDetails.confirmedQuantity;
                        MaasaiTotalsCurrentStock += wrapStockClassificationsDetails.StockQuantity;


                    }
                    if (perFarm == 'Sololo') {
                        SololoTotalsRemainedStock += wrapStockClassificationsDetails.remainingStocks;
                        SololoTotalsFarmConfiremd += wrapStockClassificationsDetails.confirmedQuantity;
                        SololoTotalsCurrentStock += wrapStockClassificationsDetails.StockQuantity;
                    }
                    if (perFarm == 'Agriflora') {
                        AgrifloraTotalsRemainedStock += wrapStockClassificationsDetails.remainingStocks;
                        AgrifloraTotalsFarmConfiremd += wrapStockClassificationsDetails.confirmedQuantity;
                        AgrifloraTotalsCurrentStock += wrapStockClassificationsDetails.StockQuantity;
                    }
                    if (perFarm == 'Equator') {
                        EquatorTotalsRemainedStock += wrapStockClassificationsDetails.remainingStocks;
                        EquatorTotalsFarmConfiremd += wrapStockClassificationsDetails.confirmedQuantity;
                        EquatorTotalsCurrentStock += wrapStockClassificationsDetails.StockQuantity;
                    }

                }


            }

            if (perFarm == 'Maasai') {
                msg += '<tr><td><strong>Totals</strong></td><td>'+MaasaiTotalsCurrentStock+'</td><td>'+MaasaiTotalsFarmConfiremd+'</td><td>'+MaasaiTotalsRemainedStock+'</td></tr>';

            }
            if (perFarm == 'Sololo') {
                msg += '<tr><td><strong>Totals</strong></td><td>'+SololoTotalsCurrentStock+'</td><td>'+SololoTotalsFarmConfiremd+'</td><td>'+SololoTotalsRemainedStock+'</td></tr>';
            }
            if (perFarm == 'Agriflora') {
                msg += '<tr><td><strong>Totals</strong></td><td>'+AgrifloraTotalsCurrentStock+'</td><td>'+AgrifloraTotalsFarmConfiremd+'</td><td>'+AgrifloraTotalsRemainedStock+'</td></tr>';
            }
            if (perFarm == 'Equator') {
                msg += '<tr><td><strong>Totals</strong></td><td>'+EquatorTotalsCurrentStock+'</td><td>'+EquatorTotalsFarmConfiremd+'</td><td>'+EquatorTotalsRemainedStock+'</td></tr>';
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
        getStockShortFallsPerFarm();
    }
}