package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QRaw2HanwhaLifeMonthlyFyc is a Querydsl query type for Raw2HanwhaLifeMonthlyFyc
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QRaw2HanwhaLifeMonthlyFyc extends EntityPathBase<Raw2HanwhaLifeMonthlyFyc> {

    private static final long serialVersionUID = -1422772520L;

    public static final QRaw2HanwhaLifeMonthlyFyc raw2HanwhaLifeMonthlyFyc = new QRaw2HanwhaLifeMonthlyFyc("raw2HanwhaLifeMonthlyFyc");

    public final NumberPath<Long> allowanceAmount = createNumber("allowanceAmount", Long.class);

    public final StringPath closingDate = createString("closingDate");

    public final StringPath collector = createString("collector");

    public final StringPath contractDate = createString("contractDate");

    public final NumberPath<Long> convertedInsurancePremium = createNumber("convertedInsurancePremium", Long.class);

    public final NumberPath<Long> installment = createNumber("installment", Long.class);

    public final NumberPath<Long> insurancePremium = createNumber("insurancePremium", Long.class);

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath recruiter = createString("recruiter");

    public final StringPath serialNumber = createString("serialNumber");

    public final StringPath temp1 = createString("temp1");

    public final StringPath temp2 = createString("temp2");

    public final StringPath temp3 = createString("temp3");

    public final StringPath temp4 = createString("temp4");

    public final StringPath temp5 = createString("temp5");

    public QRaw2HanwhaLifeMonthlyFyc(String variable) {
        super(Raw2HanwhaLifeMonthlyFyc.class, forVariable(variable));
    }

    public QRaw2HanwhaLifeMonthlyFyc(Path<? extends Raw2HanwhaLifeMonthlyFyc> path) {
        super(path.getType(), path.getMetadata());
    }

    public QRaw2HanwhaLifeMonthlyFyc(PathMetadata metadata) {
        super(Raw2HanwhaLifeMonthlyFyc.class, metadata);
    }

}

