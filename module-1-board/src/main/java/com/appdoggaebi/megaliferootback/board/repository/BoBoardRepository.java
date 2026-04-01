package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoBOARD00001;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BoBoardRepository
        extends JpaRepository<BoBOARD00001, Long>,
                JpaSpecificationExecutor<BoBOARD00001> {

    Page<BoBOARD00001> findByDelynOrderByIdxDesc(Integer delyn, Pageable pageable);

    Page<BoBOARD00001> findByDelynAndTitleContainingOrderByIdxDesc(Integer delyn, String title, Pageable pageable);

    List<BoBOARD00001> findByNoEmp(String noEmp);

    List<BoBOARD00001> findByParentIDX(Long parentIDX);
}
