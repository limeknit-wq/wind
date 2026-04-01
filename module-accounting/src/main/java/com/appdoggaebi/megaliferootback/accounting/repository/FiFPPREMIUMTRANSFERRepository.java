package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFPPREMIUMTRANSFER;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FiFPPREMIUMTRANSFERRepository
        extends JpaRepository<FiFPPREMIUMTRANSFER, FiFPPREMIUMTRANSFER.Id>,
                JpaSpecificationExecutor<FiFPPREMIUMTRANSFER> {

    List<FiFPPREMIUMTRANSFER> findByAccyymm(String accyymm);

    List<FiFPPREMIUMTRANSFER> findByAccyymmAndCdDept(String accyymm, String cdDept);

    List<FiFPPREMIUMTRANSFER> findByAccyymmAndNoEmp(String accyymm, String noEmp);

    List<FiFPPREMIUMTRANSFER> findByNoEmp(String noEmp);

    List<FiFPPREMIUMTRANSFER> findByAccyymmAndYnSend(String accyymm, String ynSend);
}
