package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoSCORE;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface BoScoreRepository extends JpaRepository<BoSCORE, Long> {

    List<BoSCORE> findByTablenameAndIdx(String tablename, Long idx);

    Optional<BoSCORE> findByTablenameAndIdxAndNoEmp(String tablename, Long idx, String noEmp);
}
