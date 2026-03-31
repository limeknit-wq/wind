package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QRaw2HanwhaLifeNewContract is a Querydsl query type for Raw2HanwhaLifeNewContract
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QRaw2HanwhaLifeNewContract extends EntityPathBase<Raw2HanwhaLifeNewContract> {

    private static final long serialVersionUID = -1897153219L;

    public static final QRaw2HanwhaLifeNewContract raw2HanwhaLifeNewContract = new QRaw2HanwhaLifeNewContract("raw2HanwhaLifeNewContract");

    public final StringPath closingDate = createString("closingDate");

    public final StringPath contractDate = createString("contractDate");

    public final StringPath contractorName = createString("contractorName");

    public final NumberPath<Long> fycRecruitCommission = createNumber("fycRecruitCommission", Long.class);

    public final NumberPath<Long> ncaFycAdjustedMonthStart = createNumber("ncaFycAdjustedMonthStart", Long.class);

    public final StringPath paymCyclCode = createString("paymCyclCode");

    public final StringPath policyNumber = createString("policyNumber");

    public final NumberPath<Long> premium1 = createNumber("premium1", Long.class);

    public final NumberPath<Long> premium2 = createNumber("premium2", Long.class);

    public final StringPath productName = createString("productName");

    public final StringPath recruiter = createString("recruiter");

    public final StringPath serialNumber = createString("serialNumber");

    public final StringPath temp1 = createString("temp1");

    public final StringPath temp2 = createString("temp2");

    public final StringPath temp3 = createString("temp3");

    public final StringPath temp4 = createString("temp4");

    public final StringPath temp5 = createString("temp5");

    public final NumberPath<Long> totalConvertedMonthStart = createNumber("totalConvertedMonthStart", Long.class);

    public QRaw2HanwhaLifeNewContract(String variable) {
        super(Raw2HanwhaLifeNewContract.class, forVariable(variable));
    }

    public QRaw2HanwhaLifeNewContract(Path<? extends Raw2HanwhaLifeNewContract> path) {
        super(path.getType(), path.getMetadata());
    }

    public QRaw2HanwhaLifeNewContract(PathMetadata metadata) {
        super(Raw2HanwhaLifeNewContract.class, metadata);
    }

}

