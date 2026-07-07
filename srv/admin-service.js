const cds = require("@sap/cds");

module.exports = class AdminService extends cds.ApplicationService {

    async init() {

        /* ===========================================================
           LOCAL ENTITIES
        =========================================================== */

        const {
            Vendors,
            Invoices,
            InvoiceItems,
            Attachments,
            ApprovalHistory
        } = this.entities;

        /* ===========================================================
           REMOTE SERVICES
        =========================================================== */

        // this.S4bupa = await cds.connect.to("API_BUSINESS_PARTNER");
        // this.remoteService = await cds.connect.to("RemoteService");

        // const { BusinessPartner } = this.remoteService.entities;

        /* ===========================================================
           HELPER FUNCTIONS
        =========================================================== */

        const isAdmin = (req) => req.user.is("Admin");
        const isApprover = (req) => req.user.is("Approver");
        const isVendorManager = (req) => req.user.is("VendorManager");
        const isViewer = (req) => req.user.is("Viewer");

        /* ===========================================================
           BEFORE CREATE VENDOR
        =========================================================== */

        this.before("CREATE", Vendors, async (req) => {

            if (!isAdmin(req)) {
                return req.reject(
                    403,
                    "Only administrators can create vendors."
                );
            }

            if (!req.data.vendorCode) {
                return req.reject(
                    400,
                    "Vendor Code is mandatory."
                );
            }

            if (!req.data.vendorName) {
                return req.reject(
                    400,
                    "Vendor Name is mandatory."
                );
            }

            const existing = await SELECT.one
                .from(Vendors)
                .where({
                    vendorCode: req.data.vendorCode
                });

            if (existing) {

                return req.reject(
                    400,
                    `Vendor ${req.data.vendorCode} already exists.`
                );

            }

            req.data.status = "PENDING";

        });

        /* ===========================================================
           BEFORE UPDATE VENDOR
        =========================================================== */

        this.before("UPDATE", Vendors, async (req) => {

            if (!isAdmin(req)) {

                return req.reject(
                    403,
                    "Only administrators can update vendors."
                );

            }

        });

        /* ===========================================================
           BEFORE DELETE VENDOR
        =========================================================== */

        this.before("DELETE", Vendors, async (req) => {

            if (!isAdmin(req)) {

                return req.reject(
                    403,
                    "Only administrators can delete vendors."
                );

            }

        });

        /* ===========================================================
           SOFT DELETE VENDOR
        =========================================================== */

        this.on("DELETE", Vendors, async (req) => {

            const { ID } = req.data;

            await UPDATE(Vendors)
                .set({
                    status: "DELETED"
                })
                .where({
                    ID
                });

            return "Vendor deleted successfully.";

        });

        /* ===========================================================
           BEFORE CREATE INVOICE
        =========================================================== */

        this.before("CREATE", Invoices, async (req) => {

            if (
                !isAdmin(req) &&
                !isVendorManager(req)
            ) {

                return req.reject(
                    403,
                    "You are not authorized to create invoices."
                );

            }

 
                const duplicate = await SELECT.one
                .from(Invoices)
                .where({
                    invoiceNumber: req.data.invoiceNumber
                });

            if (duplicate) {

                return req.reject(
                    400,
                    `Invoice ${req.data.invoiceNumber} already exists.`
                );

            }


            const today = new Date();

            if (
                new Date(req.data.invoiceDate) >
                today
            ) {

                return req.reject(
                    400,
                    "Invoice date cannot be in the future."
                );

            }

            if (
                new Date(req.data.dueDate) <
                new Date(req.data.invoiceDate)
            ) {

                return req.reject(
                    400,
                    "Due Date must be after Invoice Date."
                );

            }

            req.data.status = "DRAFT";

        });

        /* ===========================================================
           BEFORE UPDATE INVOICE
        =========================================================== */

        this.before("UPDATE", Invoices, async (req) => {

            const invoice = await SELECT.one
                .from(Invoices)
                .where({
                    ID: req.data.ID
                });

            if (!invoice) {

                return req.reject(
                    404,
                    "Invoice not found."
                );

            }

            if (
                invoice.status !== "DRAFT"
            ) {

                return req.reject(
                    400,
                    "Only draft invoices can be edited."
                );

            }

        });

        /* ===========================================================
           BEFORE CREATE INVOICE ITEM
        =========================================================== */

        this.before("CREATE", InvoiceItems, async (req) => {

            const item = req.data;

            if (!item.description || item.description.trim() === "") {
                return req.reject(400, "Description is mandatory.");
            }

            if (!item.quantity || Number(item.quantity) <= 0) {
                return req.reject(400, "Quantity must be greater than zero.");
            }

            if (!item.unitPrice || Number(item.unitPrice) <= 0) {
                return req.reject(400, "Unit Price must be greater than zero.");
            }

            item.totalAmount =
                Number(item.quantity) *
                Number(item.unitPrice);

        });

        /* ===========================================================
           BEFORE UPDATE INVOICE ITEM
        =========================================================== */

        this.before("UPDATE", InvoiceItems, async (req) => {

            const item = req.data;

            if (
                item.description !== undefined &&
                item.description.trim() === ""
            ) {

                return req.reject(
                    400,
                    "Description is mandatory."
                );

            }

            if (
                item.quantity !== undefined &&
                Number(item.quantity) <= 0
            ) {

                return req.reject(
                    400,
                    "Quantity must be greater than zero."
                );

            }

            if (
                item.unitPrice !== undefined &&
                Number(item.unitPrice) <= 0
            ) {

                return req.reject(
                    400,
                    "Unit Price must be greater than zero."
                );

            }

            if (
                item.quantity !== undefined ||
                item.unitPrice !== undefined
            ) {

                item.totalAmount =
                    Number(item.quantity || 0) *
                    Number(item.unitPrice || 0);

            }

        });

        /* ===========================================================
           AFTER CREATE / UPDATE INVOICE ITEM
        =========================================================== */

        this.after(
            ["CREATE", "UPDATE"],
            InvoiceItems,
            async (data) => {

                await calculateInvoiceTotal(
                    data.invoice_ID
                );

            }
        );

        /* ===========================================================
           READ BUSINESS PARTNER
        =========================================================== */

        // this.on("READ", "BusinessPartner", async (req) => {

        //     try {

        //         return await this.S4bupa.run(req.query);

        //     }

        //     catch (error) {

        //         console.error(error);

        //         return req.reject(
        //             500,
        //             "Failed to fetch Business Partners from S/4HANA."
        //         );

        //     }

        // });

        /* ===========================================================
           HELPER
           CALCULATE HEADER TOTAL
        =========================================================== */

        const calculateInvoiceTotal = async (invoiceID) => {

            const items = await SELECT
                .from(InvoiceItems)
                .where({
                    invoice_ID: invoiceID
                });

            let total = 0;

            for (const item of items) {

                total += Number(item.totalAmount);

            }

            await UPDATE(Invoices)
                .set({
                    amount: total
                })
                .where({
                    ID: invoiceID
                });

            return total;

        };

        /* ===========================================================
           HELPER
           CREATE APPROVAL HISTORY
        =========================================================== */

        const createHistory = async (

            invoiceID,

            action,

            comments,

            user

        ) => {

            await INSERT.into(
                ApprovalHistory
            ).entries({

                invoice_ID: invoiceID,

                action,

                actor: user,

                actionTime: new Date(),

                comments

            });

        };

        /* ===========================================================
           HELPER
           GET VENDOR
        =========================================================== */

        const getVendor = async (vendorID) => {

            return await SELECT.one
                .from(Vendors)
                .where({
                    ID: vendorID
                });

        };

        /* ===========================================================
           HELPER
           GET INVOICE
        =========================================================== */

        const getInvoice = async (invoiceID) => {

            return await SELECT.one
                .from(Invoices)
                .where({
                    ID: invoiceID
                });

        };

        /* ===========================================================
           ACTION : SUBMIT INVOICE
        =========================================================== */

        this.on("submitInvoice", async (req) => {

            try {

                const ID = req.params[0].ID;

                const invoice = await getInvoice(ID);

                if (!invoice) {
                    return req.reject(404, "Invoice not found.");
                }

                if (invoice.status !== "DRAFT") {
                    return req.reject(
                        400,
                        "Only draft invoices can be submitted."
                    );
                }

                const items = await SELECT
                    .from(InvoiceItems)
                    .where({
                        invoice_ID: ID
                    });

                if (items.length === 0) {
                    return req.reject(
                        400,
                        "Invoice must contain at least one line item."
                    );
                }

                const total = await calculateInvoiceTotal(ID);

                await UPDATE(Invoices)
                    .set({
                        amount: total,
                        status: "SUBMITTED",
                        submittedBy: req.user.id,
                        submittedAt: new Date()
                    })
                    .where({
                        ID
                    });

                await createHistory(
                    ID,
                    "SUBMITTED",
                    "Invoice submitted.",
                    req.user.id
                );

                return "Invoice submitted successfully.";

            }

            catch (error) {

                console.error(error);

                return req.reject(
                    500,
                    error.message
                );

            }

        });

        /* ===========================================================
           ACTION : APPROVE INVOICE
        =========================================================== */

        this.on("approveInvoice", async (req) => {

            try {

                const ID = req.params?.[0]?.ID || req.data.ID;
                const { comments } = req.data;

                const invoice = await getInvoice(ID);

                if (!invoice) {
                    return req.reject(
                        404,
                        "Invoice not found."
                    );
                }

                if (invoice.status !== "SUBMITTED") {
                    return req.reject(
                        400,
                        "Only submitted invoices can be approved."
                    );
                }

                if (
                    invoice.submittedBy === req.user.id
                ) {

                    return req.reject(
                        400,
                        "Creator cannot approve own invoice."
                    );

                }

                await UPDATE(Invoices)
                    .set({

                        status: "APPROVED",

                        approvedBy: req.user.id,

                        approvedAt: new Date(),

                        approvalComments:
                            comments

                    })
                    .where({
                        ID
                    });

                await createHistory(

                    ID,

                    "APPROVED",

                    comments || "Invoice approved.",

                    req.user.id

                );

                return "Invoice approved successfully.";

            }

            catch (error) {

                console.error(error);

                return req.reject(
                    500,
                    error.message
                );

            }

        });

        /* ===========================================================
           ACTION : REJECT INVOICE
        =========================================================== */

        this.on("rejectInvoice", async (req) => {

            try {

               const ID = req.params?.[0]?.ID || req.data.ID;
               const { reason } = req.data;

                if (!reason) {

                    return req.reject(
                        400,
                        "Rejection reason is mandatory."
                    );

                }

                const invoice = await getInvoice(ID);

                if (!invoice) {

                    return req.reject(
                        404,
                        "Invoice not found."
                    );

                }

                if (invoice.status !== "SUBMITTED") {

                    return req.reject(
                        400,
                        "Only submitted invoices can be rejected."
                    );

                }

                await UPDATE(Invoices)
                    .set({

                        status: "REJECTED",

                        rejectedBy: req.user.id,

                        rejectedAt: new Date(),

                        rejectionReason: reason

                    })
                    .where({
                        ID
                    });

                await createHistory(

                    ID,

                    "REJECTED",

                    reason,

                    req.user.id

                );

                return "Invoice rejected successfully.";

            }

            catch (error) {

                console.error(error);

                return req.reject(
                    500,
                    error.message
                );

            }

        });


        // criticality for status

this.after('READ', 'Invoices', (results) => {

  for (const p of results) {

    if (p.status === 'REJECTED') p.statusCriticality = 1;        // Red

    else if (p.status === 'PAID') p.statusCriticality = 3;    // Orange

     else if (p.status === 'SUBMITTED') p.statusCriticality = 3; 

     else if (p.status === 'APPROVED') p.statusCriticality = 2;  
    
    else p.statusCriticality = 5;                       

  }
});


        return super.init();

    }

}        