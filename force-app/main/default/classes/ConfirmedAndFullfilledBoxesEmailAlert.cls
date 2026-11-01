/**
 * Created by USER PC on 8/11/2023.
 */

public with sharing class ConfirmedAndFullfilledBoxesEmailAlert implements Schedulable  {

    public class FullfilledAndConfirmed{
        public Decimal fullfilledBoxes;
        public Decimal confirmedBoxes;
        public String farm;

        public  FullfilledAndConfirmed(Decimal fullfilledBoxes,Decimal confirmedBoxes,String farm){
            this.confirmedBoxes=confirmedBoxes;
            this.fullfilledBoxes=fullfilledBoxes;
            this.farm=farm;
        }
    }

    public static void dailyConfirmedAndFullfilledBoxesPerFarm(){

        Map<String,FullfilledAndConfirmed> fullfilledAndConfirmedMap=new Map<String,FullfilledAndConfirmed>();
        List<String> allFarms=new List<String>{
                'Maasai','Sololo','Agriflora','Equator'
        };
        for (String farm:allFarms){
            Decimal confirmedBoxes=farmOrderManagment.getConfirmedBoxes(farm,String.valueOf(Date.today().addDays(1)));
            Decimal fullfilledBoxes=farmOrderManagment.getFulfilledBoxesPerFarm(farm);
            fullfilledAndConfirmedMap.put(farm,new FullfilledAndConfirmed(fullfilledBoxes,confirmedBoxes,farm));

        }

        list<String> emailAddress = new list<String>();
        String subject = 'Confirmed and Fulfilled Boxes Report';
        emailAddress.add(System.Label.ConfirmedFullfilledBoxesEmail);
        List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setSubject(subject);

            string msg='Dear Team, <br />'+
                    'The following are confirmed boxes and fullfilled Boxes per  farm.';
        msg += '<table border="1"><thead><tr><th>Farm</th><th>ConfirmedBoxes</th><th>FulfilledBoxes</th></tr></thead><tbody>';
            for(String typ:fullfilledAndConfirmedMap.keySet())
            {

                msg += '<tr><td>'+fullfilledAndConfirmedMap.get(typ).farm+'</td><td>'+fullfilledAndConfirmedMap.get(typ).confirmedBoxes+'</td><td>'+fullfilledAndConfirmedMap.get(typ).fullfilledBoxes+'</td></tr>';



            }
        msg += '</tbody></table>';


        mail.setHtmlBody(msg);
          mail.setToAddresses(emailAddress);
          allmsg.add(mail);


        if(allmsg.size()>0)
        {
            // EMAIL_DISABLED
            if(false) {
            Messaging.sendEmail(allmsg,true);
            }
        }

    }

    public void execute(SchedulableContext context) {
        dailyConfirmedAndFullfilledBoxesPerFarm();
    }
}