package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVISIONPREMIUMACCOUNT;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BrDIVISIONPREMIUMACCOUNTRepository
        extends JpaRepository<BrDIVISIONPREMIUMACCOUNT, BrDIVISIONPREMIUMACCOUNT.Id> {

    List<BrDIVISIONPREMIUMACCOUNT> findByAccyymm(String accyymm);

    List<BrDIVISIONPREMIUMACCOUNT> findByAccyymmAndCdDivision(String accyymm, String cdDivision);

    List<BrDIVISIONPREMIUMACCOUNT> findByAccyymmAndCdBranch(String accyymm, String cdBranch);

    List<BrDIVISIONPREMIUMACCOUNT> findByAccyymmAndCdRegion(String accyymm, String cdRegion);
}
