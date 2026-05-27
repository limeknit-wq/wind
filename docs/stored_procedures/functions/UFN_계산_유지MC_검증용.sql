-- Type: SQL_TABLE_VALUED_FUNCTION

/*************************************************************
                UFN_계산_유지MC

 --내용 : 증권번호에 대한 유지MC 계산
 
 --1.2019.03.11 백성흠

 -- select * from dbo.UFN_계산_유지MC_검증용('ISR112','0012415327','201904')
 *************************************************************/
CREATE FUNCTION [dbo].[UFN_계산_유지MC_검증용]
(@보험사코드  VARCHAR(10)
 ,@증권번호    VARCHAR(50)
 ,@기준년월    VARCHAR(6)
)
RETURNS @TBL TABLE
/*
(
  유지MC  NUMERIC(18,0) DEFAULT 0
)
*/
--검증용
( 
  seq          int default 0,
  계약상태     varchar(10) DEFAULT '',
  계약상세상태 varchar(10) DEFAULT '',
  유지MC       NUMERIC(18,0) DEFAULT 0,
  환산P        NUMERIC(18,0) DEFAULT 0,
  지급율       FLOAT DEFAULT 0
)

AS

BEGIN
	DECLARE
	     @회사코드            VARCHAR(10) = '0000000001' --메트라이프금융서비스
		,@회차		          SMALLINT = 1
		,@계약상태		      VARCHAR(10) = ''
		,@계약상세상태	      VARCHAR(10) = ''
		,@계약일자	          VARCHAR(8) = ''
		,@보종코드   	      VARCHAR(20) = ''
		,@지급율  	          FLOAT = 0
		,@MC_1차년도          NUMERIC(18,0) = 0
		,@유지MC	          NUMERIC(18,0) = 0
		,@이전해약실효시회차  SMALLINT = 0
		,@시작일자	          VARCHAR(8) = ''
		,@최종납입회차        SMALLINT = 1
		,@입금보험료          NUMERIC(18,0) = 0
		,@이전입금보험료      NUMERIC(18,0) = 0
		,@감액MC제외          VARCHAR(1) = 'N'

	SELECT @계약일자 = 계약일자, @보종코드 = 보종코드 
	  FROM 계약마스터 (NOLOCK) 
	 WHERE 증권번호 = @증권번호 AND 보험사코드 = @보험사코드;
 
    DECLARE AA CURSOR FOR
    
	SELECT 회차, 계약상태, 계약상세상태, MC_1차년도, 시작일자
	  FROM 계약상태이력 (NOLOCK) 
	 WHERE 증권번호 = @증권번호 
	   AND 보험사코드 = @보험사코드 
	   AND 시작일자 <= @기준년월+'31'
       AND MC_1차년도 <> 0          --환산P 없는 자료 제외
	 ORDER BY 회차,시작일자,종료일자

	OPEN AA;

	FETCH NEXT FROM AA INTO  @회차, @계약상태, @계약상세상태, @MC_1차년도, @시작일자
	     
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		SET @감액MC제외 = 'N';

		--1.제일 처음 MC
		IF (@계약상태 = 'C01' AND @계약상세상태 = '001') SET @유지MC = @유지MC + @MC_1차년도
		
		--2.부활/감액/실효,해약 : 최초 모집MC - 감액성적
		ELSE IF ( (@계약상태 = 'C01' AND @계약상세상태 = '002')
		       OR (@계약상태 IN ('C02','C04','C05','C07','C08','C12'))  --청약철회(C02),반송(C04),해지(C05),실효(C07),해약(C08),마감후철회(C12)
			   OR (@계약상태 = 'C01' AND @계약상세상태 = '004')  --부활건 : 정상(C01), 계약상세상태 = 004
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

			--감액 : 기준년월에 보험료 납입 후 감액인 경우는 기준년월에 감액 반영 안함.
			--기준년월 이전에 감액건을 그대로 감액 반영
			----------------------------------------------------------------//끝
			IF ((LEFT(@시작일자,6) = @기준년월) AND (@계약상태 = 'C01' AND @계약상세상태 = '002'))
			BEGIN
			     SET @최종납입회차 = 0
				 SET @입금보험료 = 0
				 SET @이전입금보험료 = 0

			     --감액후 납입인지 체크
				 --12회차 납입보험료 = 13회차 납입보험료 : 감액 전 납입 -> 감액 MC 제외
				 --12회차 납입보험료 > 13회차 납입보험료 : 감액 후 납입 -> 감액 MC 반영
				 
				 --1.기준년월 마직막 회차 조회
                 SELECT @최종납입회차 = MAX(납입회차)
                   FROM 계약_수금마스터 (NOLOCK)
 	              WHERE 증권번호 = @증권번호
				    AND 보험사코드 = @보험사코드
				    AND 최종입금일 <= @기준년월+'31' --※중요.최종납입일자 기준임

				 --2.기준년월 마직막 회차의 납입보험료 조회
				 SELECT @입금보험료 = ISNULL(A.입금보험료,0)
				   FROM 계약_수금마스터 A (NOLOCK)
				  WHERE A.증권번호 = @증권번호
				    AND A.보험사코드 = @보험사코드
				    AND A.최종입금일 <= @기준년월+'31' --※중요.최종납입일자 기준임 
				    AND A.납입회차 = @최종납입회차
				 
				 --3.기준년월 이전 회차의 납입보험료 조회
				 SELECT @이전입금보험료 = ISNULL(A.입금보험료,0)
				   FROM 계약_수금마스터 A (NOLOCK)
				  WHERE A.증권번호 = @증권번호
				    AND A.보험사코드 = @보험사코드
				    AND A.최종입금일 <= @기준년월+'31' --※중요.최종납입일자 기준임 
				    AND A.납입회차 = (@최종납입회차 - 1)

                 --4.12회차 납입보험료 = 13회차 납입보험료 : 감액 전 납입 -> 감액 MC 제외
				 IF @이전입금보험료 = @입금보험료 SET @감액MC제외 = 'Y';


				 INSERT INTO @TBL(seq,계약상태,계약상세상태,유지MC,환산P,지급율) VALUES(@최종납입회차,@계약상태,@계약상세상태,@입금보험료,@이전입금보험료,@지급율)
			END
			----------------------------------------------------------------//끝


			SELECT @지급율 = (CASE @회차 + 1 
									WHEN 1  THEN RATE01 WHEN 2  THEN RATE02 WHEN 3  THEN RATE03 WHEN 4  THEN RATE04 WHEN 5  THEN RATE05
									WHEN 6  THEN RATE06 WHEN 7  THEN RATE07 WHEN 8  THEN RATE08 WHEN 9  THEN RATE09 WHEN 10 THEN RATE10
									WHEN 11 THEN RATE11 WHEN 12 THEN RATE12 WHEN 13 THEN RATE13 WHEN 14 THEN RATE14 WHEN 15 THEN RATE15
									WHEN 16 THEN RATE16 WHEN 17 THEN RATE17 WHEN 18 THEN RATE18 WHEN 19 THEN RATE19 WHEN 20 THEN RATE20
									WHEN 21 THEN RATE21 WHEN 22 THEN RATE22 WHEN 23 THEN RATE23 WHEN 24 THEN RATE24 
									ELSE 0 
								    END)
			   FROM FAV5_RETURNRATE_TABLE_F30 (NOLOCK) 
			  WHERE CD_DEPT  = @회사코드
			    AND ISRCORPCD = @보험사코드
			    AND 보종코드  = @보종코드
			    AND LEFT(@계약일자,6) BETWEEN 적용년월시작 AND 적용년월종료

			IF @감액MC제외 = 'Y'
			BEGIN
			     SET @지급율 = 0;
            END
					    
			--지급율 = 0 이면 ERROR 이므로
		    IF @지급율 <> 0 SET @유지MC = @유지MC + (@MC_1차년도 / (@지급율/100.0))
			--IF @지급율 <> 0 SET @유지MC =  (@MC_1차년도 / (@지급율/100.0)) --검증용
		END

		--3.대체계약(C11),대체취소(C15) : 회차와 상관없이 100% 성적 반영
		ELSE IF ( (@계약상태 = 'C11' AND @계약상세상태 = '')  --대체계약 : 대체계약(C11), 계약상세상태 = ''
			   OR (@계약상태 = 'C15' AND @계약상세상태 = '')  --대체취소 : 대체취소(C15), 계약상세상태 = ''
		        )
		BEGIN
		    
			SELECT @지급율 = 100;
						    
			--지급율 = 0 이면 ERROR 이므로
		    IF @지급율 <> 0 SET @유지MC = @유지MC + (@MC_1차년도 / (@지급율/100.0))
		END

		--검증용
		INSERT INTO @TBL(seq,계약상태,계약상세상태,유지MC,환산P,지급율) VALUES(@회차,@계약상태,@계약상세상태,@유지MC,@MC_1차년도,@지급율)

		FETCH NEXT FROM AA INTO @회차, @계약상태, @계약상세상태, @MC_1차년도, @시작일자

	END	
			
    --INSERT INTO @TBL(유지MC) VALUES(@유지MC)

	CLOSE AA;
	DEALLOCATE AA;
	
	RETURN;
END

