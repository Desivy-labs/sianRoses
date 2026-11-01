/**
 * Created by USER PC on 8/13/2023.
 */

public with sharing class ForecastUnallocatedEmailAlertAgriEqu implements Schedulable {

    public static void getForecastUnallocatedPerFarm(){


        ForecastSummary.WrapForecastDetails wrapForecastDetails=new ForecastSummary.WrapForecastDetails();
        Map<String,List<ForecastSummary.WrapForecatClassification>> wrapForecatClassificationMap =new Map<String, List<ForecastSummary.WrapForecatClassification>>();

        List<String> allFarms=new List<String>{
                'Agriflora'
        };
        for (String farm:allFarms){
            Integer nextWeek= Integer.valueOf(system.now().format('w'))+0;
            List<ForecastSummary.WrapForecatClassification> wrapForecatClassifications=(List<ForecastSummary.WrapForecatClassification>) ForecastSummary.getForecastDetailsSummary(nextWeek,farm).forecastSummrybyLength;
            wrapForecatClassificationMap.put(farm,wrapForecatClassifications);
        }
        list<String> emailAddress = new list<String>();
        emailAddress.add(System.Label.ForecastUnallocated);
        List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
        for (String farm:wrapForecatClassificationMap.keySet()){

            String subject = 'Unallocated Forecast Per Farm Report';
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setSubject(subject);

            string msg='Dear Team, <br />'+
                    'The following is unallocated forecast for  '+farm+'.';
            msg += '<table border="1"><thead><tr><th>Classification</th><th>Variety</th><th>Color</th><th>Length 35</th><th>Length 40</th><th>Length 50</th><th>Length 60</th><th>Length 70</th><th>Length 80</th><th>Length 90</th><th>Length 100</th><th>Total</th></tr></thead><tbody>';

            for (ForecastSummary.WrapForecatClassification wrapForecatClassification1:wrapForecatClassificationMap.get(farm)){

                for (ForecastSummary.WrapDisplayDetails fWrapDisplayDetails:wrapForecatClassification1.forecstDetails){
                    System.debug('fwrap'+fWrapDisplayDetails);
                    msg += '<tr><td>'+wrapForecatClassification1.classification+'</td><td>'+fWrapDisplayDetails.flowerName+'</td><td>'+fWrapDisplayDetails.flowerColor+'</td><td>'+fWrapDisplayDetails.length35+'</td><td>'+fWrapDisplayDetails.length40+'</td><td>'+fWrapDisplayDetails.length50+'</td><td>'+fWrapDisplayDetails.length60+'</td><td>'+fWrapDisplayDetails.length70+'</td><td>'+fWrapDisplayDetails.length80+'</td><td>'+fWrapDisplayDetails.length90+'</td><td>'+fWrapDisplayDetails.length100+'</td><td>'+fWrapDisplayDetails.Total+'</td></tr>';

                }



            }
            msg += '</tbody></table>';
            mail.setHtmlBody(msg);
            mail.setToAddresses(emailAddress);
            allmsg.add(mail);



        }
        // TO TURN ON THIS EMAIL, UNCOMMENT THE LINE BELOW
       // if(allmsg.size()>0)
       if(false)
        {
            Messaging.sendEmail(allmsg,true);
        }


    }
    public void execute(SchedulableContext context) {
        getForecastUnallocatedPerFarm();
    }

}