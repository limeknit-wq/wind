package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.FsIMPERFECTSALES;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FsIMPERFECTSALESRepository extends JpaRepository<FsIMPERFECTSALES, FsIMPERFECTSALES.Id> {

    List<FsIMPERFECTSALES> findByAccyymm(String accyymm);

    List<FsIMPERFECTSALES> findByCdBranch(String cdBranch);

    List<FsIMPERFECTSALES> findByAccyymmAndCdBranch(String accyymm, String cdBranch);
}
