







-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.06.07
-- Description: interface 인별 수수료상세내역 데이터 등록

-- MLK 측에서 PAY_002_월별 (ex. PAY_002_201903) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 월batch
-- docu-id	: 수수료 - 002
-- 전문내역 : 인별 수수료상세내역
-- 특이사항 : 인별 수수료상세내역
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_수수료002_인별수수료상세내역]
@파일명						AS VARCHAR(50)
, @처리여부					AS VARCHAR(1)--MET 실DB로 이관여부
, @마감년월					AS VARCHAR(6)
, @설계사코드				AS VARCHAR(8)
, @설계사명					AS VARCHAR(100)
, @마감시점영업직책코드		AS VARCHAR(4)
, @마감시점영업직책명		AS VARCHAR(100)
, @해촉일자					AS VARCHAR(8)
, @모집커미션1차년			AS NUMERIC(15, 0)
, @유지커미션1차년			AS NUMERIC(15, 0)
, @유지커미션2차년			AS NUMERIC(15, 0)
, @유지커미션3차년			AS NUMERIC(15, 0)
, @부활커미션1차년			AS NUMERIC(15, 0)
, @Producntion_Bonus1		AS NUMERIC(15, 0)
, @Production_Bonus2		AS NUMERIC(15, 0)
, @mentor_Bonus				AS NUMERIC(15, 0)
, @수금수당					AS NUMERIC(15, 0)
, @OA						AS NUMERIC(15, 0)
, @PC						AS NUMERIC(15, 0)
, @환수커미션1차년			AS NUMERIC(15, 0)
, @환수커미션2차년			AS NUMERIC(15, 0)
, @환수커미션3차년			AS NUMERIC(15, 0)
, @Production_Bonus환수1	AS NUMERIC(15, 0)
, @Production_Bonus환수2	AS NUMERIC(15, 0)
, @mentor_Bonus환수			AS NUMERIC(15, 0)
, @지급합계					AS NUMERIC(15, 0)
, @환수합계					AS NUMERIC(15, 0)
, @PB1_유지가감률			AS NUMERIC(5, 0)
, @PB1_실지급률				AS NUMERIC(5, 0)
, @Mentoring_Bonus_지급률	AS NUMERIC(4, 2)
, @Mentoring_Bonus_환수율	AS NUMERIC(4, 3)
, @등록일자					AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		INSERT INTO INTERFACE_수수료002_인별수수료상세내역(
				파일명						, 처리여부				, 마감년월					, 설계사코드				, 설계사명
				, 마감시점영업직책코드		, 마감시점영업직책명	, 해촉일자					, 모집커미션1차년			, 유지커미션1차년
				, 유지커미션2차년			, 유지커미션3차년		, 부활커미션1차년			, Producntion_Bonus1		, Production_Bonus2
				, mentor_Bonus				, 수금수당				, OA						, PC						, 환수커미션1차년
				, 환수커미션2차년			, 환수커미션3차년		, Production_Bonus환수1		, Production_Bonus환수2		, mentor_Bonus환수
				, 지급합계					, 환수합계				, PB1_유지가감률			, PB1_실지급률				, Mentoring_Bonus_지급률
				, Mentoring_Bonus_환수율	, 등록일자
		) VALUES (
				@파일명						, @처리여부				, @마감년월					, @설계사코드				, @설계사명
				, @마감시점영업직책코드		, @마감시점영업직책명	, @해촉일자					, @모집커미션1차년			, @유지커미션1차년
				, @유지커미션2차년			, @유지커미션3차년		, @부활커미션1차년			, @Producntion_Bonus1		, @Production_Bonus2
				, @mentor_Bonus				, @수금수당				, @OA						, @PC						, @환수커미션1차년
				, @환수커미션2차년			, @환수커미션3차년		, @Production_Bonus환수1	, @Production_Bonus환수2	, @mentor_Bonus환수
				, @지급합계					, @환수합계				, @PB1_유지가감률			, @PB1_실지급률				, @Mentoring_Bonus_지급률
				, @Mentoring_Bonus_환수율	, GETDATE()
		)
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

