public with sharing class OppDiscountRollup {
    public class Req {
        @InvocableVariable(required=true) public Id oppId;
    }
    @InvocableMethod(label='Roll up discount to Opportunity' description='Computes average discount % from OpportunityLineItems and writes a note to Opportunity.Description')
    public static void roll(List<Req> reqs){
        Set<Id> oppIds = new Set<Id>();
        for (Req r : reqs) if (r != null && r.oppId != null) oppIds.add(r.oppId);
        if (oppIds.isEmpty()) return;

        List<OpportunityLineItem> lines = [
            SELECT OpportunityId, UnitPrice, TotalPrice
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Map<Id, Decimal> sumPct = new Map<Id, Decimal>();
        Map<Id, Integer> cnt = new Map<Id, Integer>();

        for (OpportunityLineItem oli : lines) {
            if (oli.UnitPrice != null && oli.UnitPrice != 0) {
                Decimal pct = (oli.UnitPrice - oli.TotalPrice) / oli.UnitPrice;
                Id oid = oli.OpportunityId;
                sumPct.put(oid, (sumPct.containsKey(oid) ? sumPct.get(oid) : 0) + pct);
                cnt.put(oid, (cnt.containsKey(oid) ? cnt.get(oid) : 0) + 1);
            }
        }

        List<Opportunity> updates = new List<Opportunity>();
        for (Id oid : oppIds) {
            Decimal avg = 0;
            if (sumPct.containsKey(oid) && cnt.get(oid) > 0) {
                avg = sumPct.get(oid) / cnt.get(oid);
            }
            String note = 'Avg Discount: ' + String.valueOf((avg*100).setScale(2)) + '%';
            updates.add(new Opportunity(Id=oid, Description=note));
        }
        if (!updates.isEmpty()) {
            update updates;
        }
    }
}