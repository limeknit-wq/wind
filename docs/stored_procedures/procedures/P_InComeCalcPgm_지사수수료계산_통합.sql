
/***************************************************************
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	지사수수료계산_통합

-- 변경이력	:	
-- 참고사항	: IS_ACCCOMPANY -> 점포마스터, HU_PERSON -> 사원마스터

-- DROP Proc [P_InComeCalcPgm_지사수수료계산_통합]

-- EXEC P_InComeCalcPgm_지사수수료계산_통합 '201802','ISR120','0000000001','BATCH','JISA',NULL,NULL,'ADMIN'
-- EXEC P_InComeCalcPgm_지사수수료계산_통합 '201802','ISR120','0000000001','BATCH','COMPANY',NULL,NULL,'ADMIN'

***************************************************************/

CREATE PROCEDURE [dbo].[P_InComeCalcPgm_지사수수료계산_통합]
  @업적년월          VARCHAR(6),
  @보험사코드	     VARCHAR(10),
  @점포코드          VARCHAR(10),
  @작업구분          VARCHAR(10),  --BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목) / REDIST(재분배작업) (※재분배 인 경우 -> 동부생명:판매촉진수수료)
  @작업내용          VARCHAR(10),  --JISA(지사) / COMPANY(회사)
  @작업항목구분코드  VARCHAR(10),  --항목구분코드별 작업시 / 특정수수료항목계산(SPECIAL) (입력값: 항목구분코드 = C01,C02,C04)
  @작업항목코드      VARCHAR(10),  --특정수수료항목계산:SPECIAL 일때만 사용 (입력값: 항목코드 = 201)
  @작업자	         VARCHAR(10)	
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

DECLARE 
  @보험사명	  AS NVARCHAR(30) = '',
  @SQL01      AS NVARCHAR(400) = ''

BEGIN
  
    IF ISNULL(@작업항목구분코드,'') = '' SET @작업항목구분코드 = ''
	IF ISNULL(@작업항목코드,'') = ''     SET @작업항목코드 = ''


	--마감여부 체크
	/*
	if @점포코드 = '0000000001'
    begin
		Raiserror('수수료 집계가 마감되어 수수료를 재 계산할 수 없습니다...',16, 1, '', '', '')
		return
	end
	*/

    --보험사별 지급수수료 계산시 원장별 기준값(증권번호 미매칭 -> 계약관리자 없는 자료, 계약상태미매칭) 체크하는 이부분에 추가할 것.
    ---------------------------------------------------------------------//START
    
    ---------------------------------------------------------------------//END
	DECLARE 
	  @보험사별테이블	  AS VARCHAR(50)   = '',
	  @SP명       AS VARCHAR(200)  = '',
	  @SQL02      AS VARCHAR(3000) = '',
	  @SQL03      AS VARCHAR(3000) = '',
	  @항목코드	  AS VARCHAR(10)

	 CREATE TABLE #보험사코드(
	  항목코드       VARCHAR(10)
	 )

	IF @보험사코드 = 'ISR000'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L','N')
			AND YN_USE = 'T'
		  END
	  ELSE IF @보험사코드 = 'ISR100'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L')
			AND YN_USE = 'T'
		  END
	  ELSE IF @보험사코드 = 'ISR200'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('N')
			AND YN_USE = 'T'
		  END
	  ELSE
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT @보험사코드 AS 항목코드
		  END

	DECLARE AA CURSOR FOR  
	
	  SELECT 항목코드
	  FROM #보험사코드
	      
	OPEN AA;

	FETCH NEXT FROM AA INTO  @항목코드
	     
	WHILE (@@FETCH_STATUS = 0)
	BEGIN

		--1.보험사별 지사수수료 계산(지점단위 계산)
		-----------------------------------------------------------------------------------------------------------------------//시작
		--지사수수료계산_기준 PROC 통합
		-- EXEC P_InComeCalcPgm_지사수수료계산_기준 @업적년월, @항목코드, @점포코드, @작업구분, @작업내용, @작업항목구분코드, @작업항목코드, 'ADMIN'
		SET @SQL01 = 'P_InComeCalcPgm_지사수수료계산_기준' + ' '''+@업적년월+''''+','+''''+@항목코드+''''+','+''''+@점포코드+''''+','+''''+@작업구분+''''+','+''''+@작업내용+''''+','+''''+@작업항목구분코드+''''+','+''''+@작업항목코드+''''+','+''''+@작업자+'''';
		EXEC(@SQL01);
		-----------------------------------------------------------------------------------------------------------------------//끝


		--2.보험사별 지사수수료 계산(팀/FP(계약관리자)/증권번호)단위 계산)
		--회사(COMPANY)는 계산하지 않는다.
		-----------------------------------------------------------------------------------------------------------------------//시작
	
		IF (@작업내용 = 'JISA')
		BEGIN
			 SET @SQL01 = '';

			 --지사수수료계산_기준_기타 PROC 통합
			 -- EXEC P_InComeCalcPgm_지사수수료계산_기준_기타 @업적년월, @항목코드, @점포코드, @작업구분, @작업내용, @작업항목구분코드, @작업항목코드, 'ADMIN'
			 SET @SQL01 = 'P_InComeCalcPgm_지사수수료계산_기준_기타' + ' '''+@업적년월+''''+','+''''+@항목코드+''''+','+''''+@점포코드+''''+','+''''+@작업구분+''''+','+''''+@작업내용+''''+','+''''+@작업항목구분코드+''''+','+''''+@작업항목코드+''''+','+''''+@작업자+'''';
			 EXEC(@SQL01);
		END
	
		-----------------------------------------------------------------------------------------------------------------------//끝

	FETCH NEXT FROM AA INTO @항목코드

	END
	     
	CLOSE AA;
	DEALLOCATE AA;
END



