package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoREPLYCOMMENT;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BoReplyCommentRepository extends JpaRepository<BoREPLYCOMMENT, Long> {

    List<BoREPLYCOMMENT> findByBoardIdAndIdxAndDelYnOrderBySeqAsc(String boardId, Long idx, Integer delYn);

    List<BoREPLYCOMMENT> findByBoardIdAndIdxOrderBySeqAsc(String boardId, Long idx);
}
