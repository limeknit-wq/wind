

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_기초생성_통합]
/*========================================================*/
-- 작성일	:	2016.09.29
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 정산대상 자료 자동 생성
-- 변경이력	:	
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)
--,@CD_REGION			AS	NVARCHAR(10)
--,@CD_DIVISION		AS	NVARCHAR(10)
--,@CD_BRANCH			AS	NVARCHAR(10)

,@시작회차			AS	SMALLINT
,@종료회차			AS	SMALLINT
,@계약시작일자		AS	NVARCHAR(8)
,@계약종료일자		AS	NVARCHAR(8)

, @작업구분	        AS	NVARCHAR(10)   --[FP수수료 정산자료(본사) 화면에서의 TAB 번호 사용] 01:신계약/유지, 02:환수, 03:부활, 04:일반/화재/일시납, 05:자동차, 06:엑셀자료


,@보험사			AS	NVARCHAR(20)


,@작업자			AS	NVARCHAR(10)
AS

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

DECLARE @MESSAGE	AS  NVARCHAR(200);

	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_ACCOUNT_CLOSE
				WHERE	ACCYYMM = @업적년월
				AND		CD_BRANCH = @점포코드
				AND		YN_CLOSE = 'T'
				AND		YN_ROWDATA = 'F'
				)
		BEGIN
			SET @MESSAGE = '이미 마감되었거나 자료생성 기능이 활성화되지 않아 자료를 생성할 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END

		IF @점포코드 = '0000000001' SET @점포코드 = ''


		/****************************************************************************************************************************/
		--생보
		--교보
		IF @작업구분 <> '05'
		BEGIN
			IF @보험사 = 'ISR101'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_교보생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--동부
			IF @보험사 = 'ISR102'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_동부생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--동양
			IF @보험사 = 'ISR103'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_동양생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--흥국
			IF @보험사 = 'ISR104'
				EXEC P_FPInComeCalcDataPgm_흥국생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
			--KDB
			IF @보험사 = 'ISR105'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_KDB생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--미래에셋
			IF @보험사 = 'ISR106'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_미래에셋생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--한화
			IF @보험사 = 'ISR107'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_한화생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--삼성
			IF @보험사 = 'ISR108'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_삼성생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--AIA
			IF @보험사 = 'ISR109'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_AIA생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--알리안츠
			IF @보험사 = 'ISR110'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_알리안츠생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--신한
			IF @보험사 = 'ISR111'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_신한생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--메트라이프
			IF @보험사 = 'ISR112'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_메트라이프생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--DGB
			IF @보험사 = 'ISR113'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_DGB생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--라이나
			IF @보험사 = 'ISR114'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_라이나생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--PCA
			IF @보험사 = 'ISR115'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_PCA생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--농협
			IF @보험사 = 'ISR116'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_농협생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--현대라이프
			IF @보험사 = 'ISR117'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_현대라이프_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--ING
			IF @보험사 = 'ISR118'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_ING생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--KB생
			IF @보험사 = 'ISR119'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_KB생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END

			--처브라이프
			IF @보험사 = 'ISR120'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_처브라이프_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END

			--푸르덴셜생명
			IF @보험사 = 'ISR121'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_푸르덴셜생명_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END

			--IBK연금
			IF @보험사 = 'ISR122'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_IBK연금_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
		
			/****************************************************************************************************************************/
			--손보
			--KB손
			IF @보험사 = 'ISR201'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_KB손보_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			 --동부
			IF @보험사 = 'ISR202'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_동부화재_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--MG
			IF @보험사 = 'ISR203'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_MG손보_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--AIG
			IF @보험사 = 'ISR204'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_AIG손보_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--메리츠
			IF @보험사 = 'ISR205'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_메리츠화재_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--한화
			IF @보험사 = 'ISR206'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_한화손보_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--현대해상
			IF @보험사 = 'ISR207'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_현대해상_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--흥국
			IF @보험사 = 'ISR208'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_흥국화재_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--롯데
			IF @보험사 = 'ISR209'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_롯데손보_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--삼성
			IF @보험사 = 'ISR210'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_삼성화재_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자
				END
			--더케이손보
			IF @보험사 = 'ISR211'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_더케이손보_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
			--농협손
			IF @보험사 = 'ISR212'
				BEGIN
					EXEC P_FPInComeCalcDataPgm_농협손보_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
				END
		END	
		

		--자동차

		ELSE IF @작업구분 = '05'
		BEGIN
			EXEC P_FPInComeCalcDataPgm_자동차_기초생성 @업적년월, @점포코드, @시작회차, @종료회차, @계약시작일자, @계약종료일자, @작업구분, @작업자;
		END

END


