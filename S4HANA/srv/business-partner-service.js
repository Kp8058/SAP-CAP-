
module.exports = cds.service.impl(async function () {

    //    const bupa = await cds.connect.to("API_BUSINESS_PARTNER");
    // this.on("READ", "BusinessPartner", 
    //     req => bupa.run(req.query));


    const bupa = await cds.connect.to("API_BUSINESS_PARTNER");
    this.on("READ", "BusinessPartner", async (req) => {
        req.query.limit(10);
        return await bupa.run(req.query);
    })



});