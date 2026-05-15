package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFPPREMIUMTRANSFER;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QFiFPPREMIUMTRANSFER.fiFPPREMIUMTRANSFER;

@Repository
public class FiFPPREMIUMTRANSFERQdslRepository {

    private final JPAQueryFactory queryFactory;

    public FiFPPREMIUMTRANSFERQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<FiFPPREMIUMTRANSFER> search(String accyymm, String cdDept,
                                              String headquartersCode, String branchCode,
                                              String subBranchCode, String teamCode,
                                              String noEmp, String nmKorname,
                                              String ynSend, String excludePayment) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkAccyymm(accyymm))
                .and(checkCdDept(cdDept))
                .and(checkHeadquartersCode(headquartersCode))
                .and(checkBranchCode(branchCode))
                .and(checkSubBranchCode(subBranchCode))
                .and(checkTeamCode(teamCode))
                .and(checkNoEmp(noEmp))
                .and(checkNmKorname(nmKorname))
                .and(checkYnSend(ynSend))
                .and(checkExcludePayment(excludePayment));
        return queryFactory.selectFrom(fiFPPREMIUMTRANSFER)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkAccyymm(String accyymm) {
        return (accyymm != null && !accyymm.isEmpty()) ? fiFPPREMIUMTRANSFER.accyymm.eq(accyymm) : null;
    }

    private BooleanExpression checkCdDept(String cdDept) {
        return (cdDept != null && !cdDept.isEmpty()) ? fiFPPREMIUMTRANSFER.cdDept.eq(cdDept) : null;
    }

    private BooleanExpression checkHeadquartersCode(String headquartersCode) {
        return (headquartersCode != null && !headquartersCode.isEmpty()) ? fiFPPREMIUMTRANSFER.cdDept.like(headquartersCode + "%") : null;
    }

    private BooleanExpression checkBranchCode(String branchCode) {
        return (branchCode != null && !branchCode.isEmpty()) ? fiFPPREMIUMTRANSFER.cdDept.like(branchCode + "%") : null;
    }

    private BooleanExpression checkSubBranchCode(String subBranchCode) {
        return (subBranchCode != null && !subBranchCode.isEmpty()) ? fiFPPREMIUMTRANSFER.cdDept.like(subBranchCode + "%") : null;
    }

    private BooleanExpression checkTeamCode(String teamCode) {
        return (teamCode != null && !teamCode.isEmpty()) ? fiFPPREMIUMTRANSFER.cdDept.eq(teamCode) : null;
    }

    private BooleanExpression checkNoEmp(String noEmp) {
        return (noEmp != null && !noEmp.isEmpty()) ? fiFPPREMIUMTRANSFER.noEmp.eq(noEmp) : null;
    }

    private BooleanExpression checkNmKorname(String nmKorname) {
        return (nmKorname != null && !nmKorname.isEmpty()) ? fiFPPREMIUMTRANSFER.nmKorname.like("%" + nmKorname + "%") : null;
    }

    private BooleanExpression checkYnSend(String ynSend) {
        return (ynSend != null && !ynSend.isEmpty()) ? fiFPPREMIUMTRANSFER.ynSend.eq(ynSend) : null;
    }

    private BooleanExpression checkExcludePayment(String excludePayment) {
        return "Y".equals(excludePayment) ? fiFPPREMIUMTRANSFER.payAmount.isNull().or(fiFPPREMIUMTRANSFER.payAmount.gt(0L)) : null;
    }
}
