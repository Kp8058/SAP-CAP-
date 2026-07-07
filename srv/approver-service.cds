using { capstone.invoice as db } from '../db/schema';

@requires : 'Approver'
service ApproverService @(path:'/approver') {

    @readonly
    entity Vendors as projection on db.Vendors;

    @readonly
    entity Invoices as projection on db.Invoices  
    actions {
            action approveInvoice(comments : String);
            action rejectInvoice(reason : String);
   };

    @readonly
    entity InvoiceItems as projection on db.InvoiceItems;

    @readonly
    entity ApprovalHistory as projection on db.ApprovalHistory;

}
