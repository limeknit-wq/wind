
/*
  주요테이블 인덱스 재생성.
  A: 인사  (매주 일요일 새벽)
  B: 계약  (매월 15일 새벽)
  C: 수수료(매월 세째주 토요일새벽)
*/
 -- P_Job_index_리빌드 'A'
CREATE proc [dbo].[P_Job_index_리빌드]
@구분    varchar(10) = ''
as

 set nocount on;
  

 declare @주차  varchar(2);
 declare @요일  varchar(1); -- 1:일요일, 7:토요일 

 SELECT @주차 = CEILING((DAY(getdate()) + DATEPART(DW, LEFT(CONVERT(VARCHAR(10), getdate(), 112), 6) + '01') - 1) / 7.0);
 select @요일 =  DATEPART(DW,getdate())
  -- select @주차, @요일 


/*=====================================================================================================
모든 인덱스 다시 리빌드
http://mdj1234.tistory.com/11
======================================================================================================*/
 
 -- select DATEPART(DW,getdate()) = 7 : 토요일 , 1: 일요일 
 
if (@구분 = 'A'  and @요일 = 1 ) begin  -- 매주, 일요일 새벽., 4분소요

    /* == 인사관련 테이블 작업 === */

	  exec P_SY_JOB_이력관리 'INDEX_REUBILD_인사', 'Monthly', '매월 1주차, 일요일 새벽 인사 인덱스작업','S','처리시작'

		-- 인덱스 재생성 / 통계처리 : 점포마스터   -----------------------------------------------------------
		ALTER INDEX ALL ON dbo.점포마스터 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS 점포마스터
 
		-- 인덱스 재생성 / 통계처리 : 점포변경이력 -----------------------------------------------------------
		ALTER INDEX ALL ON dbo.점포변경이력 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS 점포변경이력
 
		-- 인덱스 재생성 / 통계처리 : 사원마스터$$ -----------------------------------------------------------
		ALTER INDEX ALL ON dbo.사원마스터$$ REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS 사원마스터$$
 
		-- 인덱스 재생성 / 통계처리 : 사원점포변경이력 -----------------------------------------------------------
		ALTER INDEX ALL ON dbo.사원점포변경이력 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS 사원점포변경이력 
 
		-- 인덱스 재생성 / 통계처리 : 사용인코드 -----------------------------------------------------------
		ALTER INDEX ALL ON dbo.사원_사용인코드 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS 사원_사용인코드
 
		-- 인덱스 재생성 / 통계처리 : sy_sysuser$$ -----------------------------------------------------------
		ALTER INDEX ALL ON dbo.sy_sysuser$$ REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS sy_sysuser$$ 
 
		-- 인덱스 재생성 / 통계처리 : 사원_직급변경이력 -----------------------------------------------------------
		ALTER INDEX ALL ON dbo.사원_직급변경이력 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS 사원_직급변경이력

		exec P_SY_JOB_이력관리 'INDEX_REUBILD_인사', 'Monthly', '매월 1주차, 일요일 새벽 인사 인덱스작업','E','처리완료'

end

-- if (@구분 = 'B'  and @주차 = 3 and @요일 = 7) begin   -- 3주차 토요일 새벽.,  2시간 10분 소요
if (@구분 = 'B'  and @주차 in(1,2,3) and @요일 = 7) begin   -- 2023-09-12 변경, 대량변경건 자주발생하여 주기변경적용, 1~3주차 토요일 새벽

    /*  === 계약관련 테이블 작업 === */
 
       exec P_SY_JOB_이력관리 'INDEX_REUBILD_계약', 'Monthly', '매월 3주차, 토요일 새벽 계약 인덱스작업','S','처리시작'

		-- 인덱스 재생성 / 통계처리 : 계약마스터 -----------------------------------------------------------
		ALTER INDEX ALL ON dbo.계약마스터 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90) -- 1:43분, 8분 ,2분
		UPDATE STATISTICS 계약마스터
 
		--  계약상태이력  -----------------------------------------------------------
		ALTER INDEX ALL ON dbo.계약상태이력 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS 계약상태이력
 
		-- 계약_수금마스터  ---------------------------------------------------------------
		ALTER INDEX ALL ON dbo.계약_수금마스터 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90) -- 24분 , 14분
		UPDATE STATISTICS 계약_수금마스터
  
		-- 계약마스터_GA   --------------------------------------------------------------------------
		ALTER INDEX ALL ON dbo.계약마스터_GA REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90) -- 1:43분, 8분 , 20초
		UPDATE STATISTICS 계약마스터_GA
 
		-- 계약상태이력_GA   ----------------------------------------------------
		ALTER INDEX ALL ON dbo.계약상태이력_GA REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS 계약상태이력_GA

		-- 수수료공유자  -----------------------------------------------------------------------
		ALTER INDEX ALL ON dbo.수수료공유자 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS 수수료공유자

		--  상품보종마스터  ------------------------------------------------------------------------
		ALTER INDEX ALL ON dbo.상품보종마스터 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		UPDATE STATISTICS 상품보종마스터
  
		-- 자동차_계약마스터  ------------------------------------------------------------------
		ALTER INDEX ALL ON dbo.자동차_계약마스터 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)   
		UPDATE STATISTICS 자동차_계약마스터

		-- 자동차비교견적   ------------------------------------------------------------------------- 
		ALTER INDEX ALL ON dbo.자동차비교견적 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90) 
		UPDATE STATISTICS 자동차비교견적

		 -- RMS_산출결과  -----------------------------------------
		ALTER INDEX ALL ON dbo.RMS_산출결과 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)   
		UPDATE STATISTICS RMS_산출결과


		exec P_SY_JOB_이력관리 'INDEX_REUBILD_계약', 'Monthly', '매월 3주차, 토요일 새벽 계약 인덱스작업','E','처리종료'

end

if (@구분 = 'C'  and @주차 = 4 and @요일 = 1 ) begin  -- 4주차 일요일 새벽.

	 /*===  수수료 관련 테이블 작업  === */
 
     exec P_SY_JOB_이력관리 'INDEX_REUBILD_수수료', 'Monthly', '매월 4주차, 일요일 새벽 수수료 인덱스작업','S','처리시작'

		 -- pay_증권번호별수수료   ----------------------------------------------------------------------------
		ALTER INDEX ALL ON dbo.pay_증권번호별수수료 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90) --  10분 ,8분40초
		UPDATE STATISTICS pay_증권번호별수수료 

		 -- 수수료상세_사원  ----------------------------------------------------------------------------------
		ALTER INDEX ALL ON dbo.수수료상세_사원 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  -- 35분, 22분
		-- 통계처리..
		UPDATE STATISTICS 수수료상세_사원    
		
		 -- 수수료상세_사원_메가리치  ----------------------------------------------------------------------------------
		ALTER INDEX ALL ON dbo.수수료상세_사원_메가리치 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  -- 35분, 10분
		-- 통계처리..
		UPDATE STATISTICS 수수료상세_사원_메가리치    
    
	 exec P_SY_JOB_이력관리 'INDEX_REUBILD_수수료', 'Monthly', '매월 4주차, 일요일 새벽 수수료 인덱스작업','E','처리종료'

end

   

/* 통계정보 업데이트

통계정보가 업데이트 되지 않으면 옵티마이저가 잘못된 통계 정보를 참조하여, 성능에 영향을 미칠수 있으므로, 통계를 주기적으로

업데이트 해줘야 한다.


* 통계 업데이트는 플랜 생성 시 영향이 있을 수 있으므로, 필히 점검떄 진행해야 한다.

*/

/*=====================================================================================================

통계 확인  

   DBCC SHOW_STATISTICS ([테이블명],[인덱스 명])

/*=====================================================================================================

데이터베이스의 모든 통계 업데이트

======================================================================================================*/

SP_UPDATESTATS

*/
