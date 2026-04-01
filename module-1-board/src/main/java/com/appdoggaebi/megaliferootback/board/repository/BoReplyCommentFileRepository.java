package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoREPLYCOMMENTFile;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BoReplyCommentFileRepository extends JpaRepository<BoREPLYCOMMENTFile, Long> {

    List<BoREPLYCOMMENTFile> findByBoardIdAndIdx(String boardId, Long idx);

    List<BoREPLYCOMMENTFile> findBySeq(Long seq);
}
