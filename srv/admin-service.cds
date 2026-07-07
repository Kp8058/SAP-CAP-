using { capstone.invoice as db } from '../db/schema';
using { API_BUSINESS_PARTNER as s4 } from './external/API_BUSINESS_PARTNER';

@requires: 'Admin'
service AdminService @(path:'/admin') {

    entity Vendors as projection on db.Vendors;

    @odata.draft.enabled
   entity Invoices as projection on db.Invoices 
   actions {

            action submitInvoice();
            action approveInvoice(comments : String);
            action rejectInvoice(reason : String);

        };

    entity InvoiceItems as projection on db.InvoiceItems;

    @readonly
    entity BusinessPartner as projection on s4.A_BusinessPartner;

    entity Attachments as projection on db.Attachments;

    entity ApprovalHistory as projection on db.ApprovalHistory;


    action syncVendors() returns String;
}