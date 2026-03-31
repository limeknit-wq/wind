package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QContractMaster is a Querydsl query type for ContractMaster
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QContractMaster extends EntityPathBase<ContractMaster> {

    private static final long serialVersionUID = 868670760L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QContractMaster contractMaster = new QContractMaster("contractMaster");

    public final NumberPath<Long> actualPaidAmount = createNumber("actualPaidAmount", Long.class);

    public final StringPath businessRegistrationNumber = createString("businessRegistrationNumber");

    public final StringPath category = createString("category");

    public final StringPath collectionApplyDate = createString("collectionApplyDate");

    public final QEmployee collectionEmployee;

    public final StringPath collectionMethod = createString("collectionMethod");

    public final NumberPath<Integer> contractCode = createNumber("contractCode", Integer.class);

    public final StringPath contractDate = createString("contractDate");

    public final StringPath contractDetailStatus = createString("contractDetailStatus");

    public final StringPath contractor = createString("contractor");

    public final StringPath contractorEmail = createString("contractorEmail");

    public final StringPath contractorHomeAddress = createString("contractorHomeAddress");

    public final StringPath contractorMailReceive = createString("contractorMailReceive");

    public final StringPath contractorMobile = createString("contractorMobile");

    public final StringPath contractorPhone = createString("contractorPhone");

    public final StringPath contractorResidentNumber = createString("contractorResidentNumber");

    public final StringPath contractorType = createString("contractorType");

    public final StringPath contractorWorkAddress = createString("contractorWorkAddress");

    public final StringPath contractorWorkPhone = createString("contractorWorkPhone");

    public final StringPath contractorWorkZipCode = createString("contractorWorkZipCode");

    public final StringPath contractorZipCode = createString("contractorZipCode");

    public final StringPath contractRegistrationType = createString("contractRegistrationType");

    public final StringPath contractStatus = createString("contractStatus");

    public final StringPath contractType = createString("contractType");

    public final NumberPath<Integer> convertedInsurancePremium = createNumber("convertedInsurancePremium", Integer.class);

    public final StringPath expiryDate = createString("expiryDate");

    public final StringPath firstPaymentDate = createString("firstPaymentDate");

    public final StringPath headOfficeManagementRemarks = createString("headOfficeManagementRemarks");

    public final NumberPath<Integer> holdInstallment = createNumber("holdInstallment", Integer.class);

    public final NumberPath<Long> insuranceAmount = createNumber("insuranceAmount", Long.class);

    public final StringPath insuranceExpiry = createString("insuranceExpiry");

    public final StringPath insuranceExpiryType = createString("insuranceExpiryType");

    public final StringPath insured = createString("insured");

    public final StringPath insuredEmail = createString("insuredEmail");

    public final StringPath insuredHomeAddress = createString("insuredHomeAddress");

    public final StringPath insuredMailReceive = createString("insuredMailReceive");

    public final StringPath insuredMobile = createString("insuredMobile");

    public final StringPath insuredPhone = createString("insuredPhone");

    public final StringPath insuredResidentNumber = createString("insuredResidentNumber");

    public final StringPath insuredType = createString("insuredType");

    public final StringPath insuredWorkAddress = createString("insuredWorkAddress");

    public final StringPath insuredWorkPhone = createString("insuredWorkPhone");

    public final StringPath insuredWorkZipCode = createString("insuredWorkZipCode");

    public final StringPath insuredZipCode = createString("insuredZipCode");

    public final StringPath lastPaymentDate = createString("lastPaymentDate");

    public final StringPath lastPaymentMonth = createString("lastPaymentMonth");

    public final QEmployee modifier;

    public final DateTimePath<java.time.LocalDateTime> modifyDate = createDateTime("modifyDate", java.time.LocalDateTime.class);

    public final NumberPath<Integer> paidInsurancePremium = createNumber("paidInsurancePremium", Integer.class);

    public final QInsuranceCompanyCode partnerCompany;

    public final NumberPath<Integer> paymentInstallment = createNumber("paymentInstallment", Integer.class);

    public final StringPath paymentMethod = createString("paymentMethod");

    public final StringPath paymentPeriod = createString("paymentPeriod");

    public final StringPath paymentType = createString("paymentType");

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath productCategory = createString("productCategory");

    public final StringPath productCode = createString("productCode");

    public final StringPath productName = createString("productName");

    public final QEmployee recruitEmployee;

    public final StringPath region = createString("region");

    public final QEmployee registrar;

    public final StringPath remarks = createString("remarks");

    public final StringPath revivalDate = createString("revivalDate");

    public final StringPath selfFamilyYn = createString("selfFamilyYn");

    public final StringPath startDate = createString("startDate");

    public final StringPath statusChangeDate = createString("statusChangeDate");

    public final StringPath subInsured = createString("subInsured");

    public final StringPath subInsuredBirthDate = createString("subInsuredBirthDate");

    public final StringPath subInsuredDetailAddress = createString("subInsuredDetailAddress");

    public final StringPath subInsuredHomeAddress = createString("subInsuredHomeAddress");

    public final StringPath subInsuredMobile = createString("subInsuredMobile");

    public final StringPath subInsuredType = createString("subInsuredType");

    public final StringPath subInsuredZipCode = createString("subInsuredZipCode");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath taxQualification = createString("taxQualification");

    public final StringPath transferContract = createString("transferContract");

    public final StringPath transferDate = createString("transferDate");

    public final StringPath vehicleNumber = createString("vehicleNumber");

    public QContractMaster(String variable) {
        this(ContractMaster.class, forVariable(variable), INITS);
    }

    public QContractMaster(Path<? extends ContractMaster> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QContractMaster(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QContractMaster(PathMetadata metadata, PathInits inits) {
        this(ContractMaster.class, metadata, inits);
    }

    public QContractMaster(Class<? extends ContractMaster> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.collectionEmployee = inits.isInitialized("collectionEmployee") ? new QEmployee(forProperty("collectionEmployee"), inits.get("collectionEmployee")) : null;
        this.modifier = inits.isInitialized("modifier") ? new QEmployee(forProperty("modifier"), inits.get("modifier")) : null;
        this.partnerCompany = inits.isInitialized("partnerCompany") ? new QInsuranceCompanyCode(forProperty("partnerCompany")) : null;
        this.recruitEmployee = inits.isInitialized("recruitEmployee") ? new QEmployee(forProperty("recruitEmployee"), inits.get("recruitEmployee")) : null;
        this.registrar = inits.isInitialized("registrar") ? new QEmployee(forProperty("registrar"), inits.get("registrar")) : null;
    }

}

