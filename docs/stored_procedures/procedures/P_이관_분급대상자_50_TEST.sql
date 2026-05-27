

/***************************************************************
                        분급대상자 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (분급대상자)
 2.기준 테이블 : met_jeo..DP_ACC_UserGuaranty_BackUp
 3.타켓 테이블 : 사원_FP입보관리_TEST

 9.작업일자/자 : 2019.04.09 백성흠 

-- 변경이력	: 
-- 참고사항	: 분급대상자 자료 생성(2018.03월부터 시작 ~ )

-- Drop Proc P_이관_분급대상자_50_TEST

-- EXEC P_이관_분급대상자_50_TEST
***************************************************************/
CREATE PROC [dbo].[P_이관_분급대상자_50_TEST]
AS
SET NOCOUNT ON;

BEGIN
	DECLARE
		 @사원코드	     VARCHAR(10) = ''
		,@적용년월	     VARCHAR(6) = ''
		,@확정일자	     VARCHAR(8) = ''
		,@등록사원코드	 VARCHAR(10) = ''
		,@등록일자	     DATETIME = ''
		,@이전적용년월	 VARCHAR(6) = ''
		,@현재년월	     VARCHAR(6) = ''

   SELECT @현재년월 = CONVERT(VARCHAR(6),GETDATE(),112);
   
--임시테이블 생성		
--******************************************************
 CREATE TABLE #임시자료(
   사원코드        VARCHAR(10),
   시작년월        VARCHAR(6),
   종료년월        VARCHAR(6),
   확정일자        VARCHAR(8),
   등록사원코드    VARCHAR(10),
   등록일자        DATETIME
   )
--******************************************************

/*
    --분급대상자 조회
    select a.UserID ,c.logInID, C.namebase,b.ApplyYear, b.ApplyMonth,convert(varchar(4),b.ApplyYear)+RIGHT('00' + CONVERT(VARCHAR, b.ApplyMonth), 2) as yymm,a.*
    from met_jeo..DP_ACC_UserGuaranty_BackUp a
         inner join Met_JEO..DP_COM_Closing b on a.ClosingID = b.ClosingID
	     inner join Met_JEO..DP_ACC_User c on a.UserID = c.UserID
    where a.GuarantyType = 'G100018'
    --and a.UserID = '6247'
    order by a.ClosingID desc,c.logInID 
 */
    -- drop table #분급대상자
    --분급대상자 임시 저장 (2018.03월부터 시작 ~ )
	--적용년월 : 마감년월+1달..
	--*************************************************************************************//시작 
	--1.과거 마감자료 저장
    select c.logInID AS 사원코드, 
	       --convert(varchar(4),b.ApplyYear)+RIGHT('00' + CONVERT(VARCHAR, b.ApplyMonth), 2) AS 적용년월,
		   CONVERT(VARCHAR(6), DATEADD(MONTH, 1, CONVERT(DATE, CONVERT(VARCHAR, ApplyYear) + RIGHT('00' + CONVERT(VARCHAR, ApplyMonth), 2) + '01')), 112) AS 적용년월,
		   REPLACE(a.ConfirmDate,'-','') AS 확정일자,
		   w.logInID   AS 등록사원코드,
		   a.writeDate AS 등록일자,
		   '마감' AS 구분
    into #분급대상자
    from met_jeo..DP_ACC_UserGuaranty_BackUp a
         inner join Met_JEO..DP_COM_Closing b on a.ClosingID = b.ClosingID
	     inner join Met_JEO..DP_ACC_User c on a.UserID = c.UserID
		 inner join Met_JEO..DP_ACC_User w on a.WriteUserID = w.UserID
    where a.GuarantyType = 'G100018'  --분급대상자
    --and c.logInID = '6247'
	--order by a.ClosingID desc,c.logInID 
    UNION ALL  --2.현재자료 반영
    select c.logInID AS 사원코드, 
	       @현재년월 AS 적용년월,
		   REPLACE(a.ConfirmDate,'-','') AS 확정일자,
		   w.logInID   AS 등록사원코드,
		   a.writeDate AS 등록일자,
		   '현재' AS 구분
    from met_jeo..DP_ACC_UserGuaranty a
	     inner join Met_JEO..DP_ACC_User c on a.UserID = c.UserID
		 inner join Met_JEO..DP_ACC_User w on a.WriteUserID = w.UserID
    where a.GuarantyType = 'G100018'  --분급대상자
    --and c.logInID = '6247'
	order by c.logInID 

	--2.마감자료 조정작업
	--------------------------------------------------------------------//시작 
	--1.오예진(000862) : 확정일자(2018.04.04) -> 위촉일자 이전 마감자료 삭제
	DELETE FROM #분급대상자 WHERE 사원코드 = '000862' AND 확정일자 = '20180404';

	--2.여미경(000896) : 확정일자(2018.06.01) -> 위촉일자 이전 마감자료 삭제
	DELETE FROM #분급대상자 WHERE 사원코드 = '000896' AND 확정일자 = '20180601';

	--3.곽정희(001323) : 확정일자(2018.12.05) -> 위촉일자 이전 마감자료 삭제
	DELETE FROM #분급대상자 WHERE 사원코드 = '001323' AND 확정일자 = '20181205';

	--4.허원(001681) : 확정일자(2019.05.20) -> 위촉일자 이전 마감자료 삭제
	DELETE FROM #분급대상자 WHERE 사원코드 = '001681';
	--------------------------------------------------------------------//끝
	--*************************************************************************************//끝
		
    DECLARE AA CURSOR FOR
    
    --분급대상자 조회 (2018.03월부터 시작 ~ )
    select 사원코드, 적용년월, 확정일자, 등록사원코드, 등록일자
	  from #분급대상자
	  --where 사원코드 in ('000859', '000862')
    order by 적용년월 ASC, 사원코드 --※순서 중요함(초기부터 자료 생성)

	OPEN AA;

	FETCH NEXT FROM AA INTO  @사원코드, @적용년월, @확정일자, @등록사원코드, @등록일자
	     
	WHILE (@@FETCH_STATUS = 0)
	BEGIN		
		--이전적용년월 <> 적용년월이 변경시 : 이전적용년월에 자료 존재하고 적용년월에 없는 사원은 분급대상자 종료건 설정하기 위함.
		IF @이전적용년월 = '' SET @이전적용년월 = @적용년월;

		--이력저장(분급자료가 여러건 존재할 수 있으므로... 확정일자 체크)
		IF NOT EXISTS(SELECT 'X' FROM #임시자료 WHERE 사원코드 = @사원코드 AND LEFT(확정일자,6) = LEFT(@확정일자,6) )
		BEGIN
		     --기존데이터 없으면 생성
		     INSERT INTO #임시자료(사원코드,시작년월,종료년월,확정일자,등록사원코드,등록일자) 
		     VALUES(@사원코드,@적용년월,'999912',@확정일자,@등록사원코드,@등록일자)
        END
	    --기존 자료 존재시 PASS

		FETCH NEXT FROM AA INTO  @사원코드, @적용년월, @확정일자, @등록사원코드, @등록일자
		
		--이전적용년월 <> 적용년월이 변경시 : 이전적용년월에 자료 존재하고 적용년월에 없는 사원은 분급대상자 종료건 설정하기 위함.		
		IF @이전적용년월 <> @적용년월
		BEGIN
		     UPDATE A
			    SET A.종료년월 = CONVERT(VARCHAR(6),DATEADD(MM,-1,@적용년월+'01'),112)  --적용년월 - 1달
			   FROM #임시자료 A
			        LEFT OUTER JOIN #분급대상자 B ON A.사원코드 = B.사원코드 AND B.적용년월 = @적용년월
              WHERE A.종료년월 = '999912'
			    AND B.사원코드 IS NULL

		     --※적용년월 반영
			 SELECT @이전적용년월 = @적용년월;
		END
		
	END	
	
	CLOSE AA;
	DEALLOCATE AA;
	

	/***********************************************************************
	   마감이력 중복으로 강제 조정작업    (시작)
	***********************************************************************/
	--1.박현정(000949) : 2018.05월만 분급대상자임
	UPDATE #임시자료 SET 종료년월 = '201805' WHERE 사원코드 = '000949' AND 시작년월 = '201805' AND 종료년월 = '201806';

	--2.최성호(000859) : 확정일자(2018.03.15) -> 2018.03월부터 분급대상자
	UPDATE #임시자료 SET 시작년월 = '201803' WHERE 사원코드 = '000859' AND 시작년월 = '201804' AND 확정일자 = '20180315';
	
	--3.남은경(001481) : 확정일자(2018.12.01) -> 2018.12월부터 분급대상자
	UPDATE #임시자료 SET 시작년월 = '201812' WHERE 사원코드 = '001481' AND 시작년월 = '201901' AND 확정일자 = '20181201';

	--4.이정진(001101) : 확정일자(2018.07.01) -> 2018.07월부터 분급대상자
	UPDATE #임시자료 SET 시작년월 = '201807' WHERE 사원코드 = '001101' AND 시작년월 = '201808' AND 확정일자 = '20180701';

	--5.전윤나(001463) : 확정일자(2019.01.01) -> 2019.01월부터 분급대상자
	UPDATE #임시자료 SET 시작년월 = '201901', 종료년월 = '999912'  WHERE 사원코드 = '001463';
	/***********************************************************************
	   마감이력 중복으로 강제 조정작업    (끝)
	***********************************************************************/

	delete a from 사원_FP입보관리_TEST a where 가입방식 ='R'  

	--최종결과 조회
	insert into 사원_FP입보관리_TEST(사원코드,사원명,주민번호, 신청일자, 계약시작일, 계약종료일,가입방식,심사상태,등록자ID,등록일자,수정일자
	           ,신청가입금액,보험료,공제금액,증액금액,가입가능금액,가입금액,수정자ID)
	SELECT a.사원코드, b.사원명, b.주민번호, a.시작년월+'01' 신청일자, a.시작년월+'01' as 계약시작일, 
	       case when a.종료년월 = '999912' then '99991231' else  convert(varchar(8), dateadd(day,-1,dateadd(mm,1,a.종료년월+'01')),112) end 계약종료일,
	       'R' 가입방식, '02' 심사상태, a.등록사원코드
		   , a.등록일자
		   ,GETDATE()  
		   ,0 AS 신청가입금액
		   ,0 AS 보험료
		   ,0 AS 공제금액
		   ,0 AS 증액금액
		   ,0 AS 가입가능금액
		   ,0 AS 가입금액
		   , a.등록사원코드  --수정자
	  FROM #임시자료 a
	       left outer join 사원마스터v b on a.사원코드 = b.사원코드
		  
	--  select * from 사원_FP입보관리_TEST a where 가입방식 ='R'  
	
-- EXEC P_이관_분급대상자_50_TEST
END


/*
--분급대상자
select a.신청일자,a.사원코드,a.사원명,a.주민번호,a.가입방식,a.계약시작일,a.계약종료일,a.심사상태
       ,b.신청일자,b.사원코드,b.사원명,b.주민번호,b.가입방식,b.계약시작일,b.계약종료일,b.심사상태
  from 사원_FP입보관리_TEST a
       left outer join 사원_FP입보관리 b on a.사원코드 = b.사원코드
	                and a.가입방식 = b.가입방식
order by a.사원코드

--분급대상자 종료대상자 조회
select a.신청일자,a.사원코드,a.사원명,a.주민번호,a.가입방식,a.계약시작일,a.계약종료일,a.심사상태
       ,b.신청일자,b.사원코드,b.사원명,b.주민번호,b.가입방식,b.계약시작일,b.계약종료일,b.심사상태
  from 사원_FP입보관리_TEST a
       inner  join 사원_FP입보관리 b on a.사원코드 = b.사원코드
	                and a.가입방식 = b.가입방식
					and  a.계약종료일 <> b.계약종료일
order by a.사원코드

--박미주(001646) 종료처리
select * from 사원_FP입보관리      where 사원코드 = '001646' and 가입방식 ='R'  
select * from 사원_FP입보관리_TEST where 사원코드 = '001646' and 가입방식 ='R'  



--문성훈(001639) 자료등록
select * from 사원_FP입보관리      where 사원코드 = '001639' and 가입방식 ='R'  
select * from 사원_FP입보관리_TEST where 사원코드 = '001639' and 가입방식 ='R'  


-- insert 사원_FP입보관리
(신청일자, 사원코드, 사원명, 소속지점코드, 주민번호, 전화번호, 가입방식, 신용조회동의여부, 위임장여부, 신청가입금액, 사서함번호, 증권번호, 증서번호, 
       보험시작일, 보험종료일, 계약시작일, 계약종료일, 입금여부, 입금일자, 입금자명, 보험료, 공제금액, 공제년월, 증액일자, 증액금액, 감액일자, 감액금액, 가입가능여부, 
       KCB신용등급, 불능사유, 타사가입내역, 가입가능금액, 가능조건, 가입금액, 심사상태, 송금상태, 송금월, 보험상태, 최종청구일자, 갱신일자, 인정금액, 비고1, 비고2, 
       서울보증한도, 보증보험조회동의, 등록자ID, 등록일자, 수정자ID, 수정일자)
select 신청일자, 사원코드, 사원명, 소속지점코드, 주민번호, 전화번호, 가입방식, 신용조회동의여부, 위임장여부, 신청가입금액, 사서함번호, 증권번호, 증서번호, 
       보험시작일, 보험종료일, 계약시작일, 계약종료일, 입금여부, 입금일자, 입금자명, 보험료, 공제금액, 공제년월, 증액일자, 증액금액, 감액일자, 감액금액, 가입가능여부, 
       KCB신용등급, 불능사유, 타사가입내역, 가입가능금액, 가능조건, 가입금액, 심사상태, 송금상태, 송금월, 보험상태, 최종청구일자, 갱신일자, 인정금액, 비고1, 비고2, 
       서울보증한도, 보증보험조회동의, 등록자ID, 등록일자, 수정자ID, 수정일자 
from 사원_FP입보관리_TEST 
where 사원코드 = '001639' and 가입방식 ='R'  


select distinct  심사상태 from 사원_FP입보관리      where 가입방식 ='R'  

select * from 사원_FP입보관리      where 가입방식 ='R' and 심사상태 = '02'

*/
 
