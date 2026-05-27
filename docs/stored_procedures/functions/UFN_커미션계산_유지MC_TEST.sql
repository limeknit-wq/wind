-- Type: SQL_TABLE_VALUED_FUNCTION




/*************************************************************
                UFN_계산_유지MC : 검증용

 --내용 : 증권번호에 대한 커미션계산용 유지MC 계산
 
 --1.2019.03.11 백성흠

 -- select * from dbo.UFN_커미션계산_유지MC_TEST('ISR112','0012282427','201907')
 *************************************************************/
CREATE FUNCTION [dbo].[UFN_커미션계산_유지MC_TEST]
(@보험사코드       VARCHAR(10)
 ,@증권번호        VARCHAR(50)
 ,@기준년월        VARCHAR(6)
 --,@해촉대상자      VARCHAR(1)   --Y/N
)
RETURNS @TBL TABLE

(
  유지MC  NUMERIC(18,0) DEFAULT 0
)

--검증용
/*
( 
  seq          int default 0,
  계약상태     varchar(10) DEFAULT '',
  계약상세상태 varchar(10) DEFAULT '',
  유지MC       NUMERIC(18,0) DEFAULT 0,
  환산P        NUMERIC(18,0) DEFAULT 0,
  지급율       FLOAT DEFAULT 0
)
*/

AS

BEGIN
	DECLARE
	     @회사코드             VARCHAR(10) = '0000000001' --메트라이프금융서비스
		,@회차		           SMALLINT = 1
		,@계약상태		       VARCHAR(10) = ''
		,@계약상세상태	       VARCHAR(10) = ''
		,@계약일자	           VARCHAR(8) = ''
		,@보종코드   	       VARCHAR(20) = ''
		,@지급율  	           FLOAT = 0
		,@MC_1차년도           NUMERIC(18,0) = 0
		,@유지MC	           NUMERIC(18,0) = 0
		,@환수MC금액           NUMERIC(18,0) = 0
		,@이전해약실효시회차   SMALLINT = 0
		,@시작일자	       VARCHAR(8) = ''
		,@종료일자	       VARCHAR(8) = ''

	SELECT @계약일자 = 계약일자, @보종코드 = 보종코드 
	  FROM 계약마스터 (NOLOCK) 
	 WHERE 증권번호 = @증권번호 AND 보험사코드 = @보험사코드;
    
	IF (ISNULL(@보종코드,'') = '' AND @보험사코드 = 'ISR112') SET @보종코드 = '생종';
   /**************************************************************************************************
	                        1.[MC성적 조정] 작업 (시작)
   --※과거 계약건 MC성적 조정작업(대체계약으로 인하여 환수MC금액 반영)
   --※커미션 수수료 계산시에만 사용함.
   ***************************************************************************************************/	
   SELECT @환수MC금액 = ISNULL(환수MC금액,0) 
     FROM 커미션_증권번호_MC성적조정 (NOLOCK) 
	WHERE 증권번호 = @증권번호  
	  AND 보험사코드 = @보험사코드 
   /**************************************************************************************************
	                        1.[MC성적 조정] 작업 (끝)
   ***************************************************************************************************/	

    DECLARE AA CURSOR FOR
    
	--1.이전년월까지 유지MC 
	SELECT 회차,시작일자,종료일자, 계약상태, 계약상세상태, MC_1차년도	 
	  FROM 계약상태이력 (NOLOCK) 
	 WHERE 증권번호 = @증권번호 
	   AND 보험사코드 = @보험사코드 
	   AND 시작일자 <= @기준년월+'31'
       AND MC_1차년도 <> 0             --환산P 없는 자료 제외    
	 ORDER BY 회차,시작일자,종료일자
	 
	OPEN AA;

	FETCH NEXT FROM AA INTO  @회차, @시작일자, @종료일자, @계약상태, @계약상세상태, @MC_1차년도
	     
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		
		--1.제일 처음 MC
		IF (@계약상태 = 'C01' AND @계약상세상태 = '001') 
		BEGIN
		     SET @유지MC = @유지MC + @MC_1차년도 - @환수MC금액;

			 --한번 반영되었으면 더이상 반영 안 되도록
			 SET @환수MC금액 = 0;
		END
		--2.부활/감액/실효,해약 : 최초 모집MC - 감액성적
		ELSE IF ( (@계약상태 = 'C01' AND @계약상세상태 = '002')        --감액
		       OR (@계약상태 IN ('C02','C04','C05','C07','C08','C12')) --청약철회(C02),반송(C04),해지(C05),실효(C07),해약(C08),마감후철회(C12)
			   OR (@계약상태 = 'C01' AND @계약상세상태 = '004')        --부활건 : 정상(C01), 계약상세상태 = 004
		        )
		BEGIN
		    --1.실효 후 -> 부활시 : 유지MC 조정하기 위함.
			----------------------------------------------------------------//시작
			--만일 해지(C05),실효(C07),해약(C08) 인 경우 회차 저장
			IF @계약상태 IN ('C02','C04','C05','C07','C08','C12')
			BEGIN
			   SET @이전해약실효시회차 = @회차;
			END
			--부활시 이전 실효/해지/해약 당시 회차로 반영해야 MC값이 맞음.
			ELSE IF ((@이전해약실효시회차 >= 1) AND (@계약상태 = 'C01' AND @계약상세상태 = '004'))
			BEGIN
			     SET @회차 = @이전해약실효시회차;
			END
			----------------------------------------------------------------//끝

			SELECT @지급율 = (CASE @회차 + 1 
									WHEN 1  THEN RATE01 WHEN 2  THEN RATE02 WHEN 3  THEN RATE03 WHEN 4  THEN RATE04 WHEN 5  THEN RATE05
									WHEN 6  THEN RATE06 WHEN 7  THEN RATE07 WHEN 8  THEN RATE08 WHEN 9  THEN RATE09 WHEN 10 THEN RATE10
									WHEN 11 THEN RATE11 WHEN 12 THEN RATE12 WHEN 13 THEN RATE13 WHEN 14 THEN RATE14 WHEN 15 THEN RATE15
									WHEN 16 THEN RATE16 WHEN 17 THEN RATE17 WHEN 18 THEN RATE18 WHEN 19 THEN RATE19 WHEN 20 THEN RATE20
									WHEN 21 THEN RATE21 WHEN 22 THEN RATE22 WHEN 23 THEN RATE23 WHEN 24 THEN RATE24 
									ELSE 100  --커미션 계산시에는 성적환수 없이 금액만 환수해야 함으로 (100%) 설정해서 : (MC성적 - 환수성적) * 지급율%
								    END)
			   FROM FAV5_RETURNRATE_TABLE_F30 (NOLOCK) 
			  WHERE CD_DEPT  = @회사코드
			    AND ISRCORPCD = @보험사코드
			    AND 보종코드  = @보종코드
			    AND LEFT(@계약일자,6) BETWEEN 적용년월시작 AND 적용년월종료
						    
			--지급율 = 0 이면 ERROR 이므로
		    IF @지급율 <> 0 SET @유지MC = @유지MC + (@MC_1차년도 / (@지급율/100.0))
			--IF @지급율 <> 0 SET @유지MC =  (@MC_1차년도 / (@지급율/100.0)) --검증용
		END

		--3.대체계약(C11),대체취소(C15) : 회차와 상관없이 100% 성적 반영
		ELSE IF ( (@계약상태 = 'C11' AND @계약상세상태 = '')  --대체계약 : 대체계약(C11), 계약상세상태 = ''
			   OR (@계약상태 = 'C15' AND @계약상세상태 = '')  --대체취소 : 대체취소(C15), 계약상세상태 = ''
		        )
		BEGIN
		    --※대체계약/대체계약취소는 커미션 지급/환수에서 수당 (지급/환수)를 함으로 해당 성적 로직은 사용하지 않음.
			SELECT @지급율 = 0;

			IF LEFT(@시작일자,6) < @기준년월 SET @지급율 = 100;
			

			--SELECT @지급율 = 100;

			--해촉자인 경우에는 성적환수(X), 금액만 환수함으로 대체계약건은 반영하지 않는다.
			--IF ISNULL(@해촉대상자,'') = 'Y' SELECT @지급율 = 0;
									    
			--지급율 = 0 이면 ERROR 이므로
		    IF @지급율 <> 0 SET @유지MC = @유지MC + (@MC_1차년도 / (@지급율/100.0))
		END

		--검증용
		--INSERT INTO @TBL(seq,계약상태,계약상세상태,유지MC,환산P,지급율) VALUES(@회차,@계약상태,@계약상세상태,@유지MC,@MC_1차년도,@지급율)

		FETCH NEXT FROM AA INTO @회차, @시작일자, @종료일자, @계약상태, @계약상세상태, @MC_1차년도

	END	
			
    INSERT INTO @TBL(유지MC) VALUES(@유지MC)

	CLOSE AA;
	DEALLOCATE AA;
	
	RETURN;
END




