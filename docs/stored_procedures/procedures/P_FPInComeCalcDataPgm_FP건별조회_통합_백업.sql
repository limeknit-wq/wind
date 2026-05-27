

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_FP건별조회_통합_백업]
/*========================================================*/
-- 작성일	:	2016.11.16
-- 작성자	:	BSPARK
-- 설명		:	FP건별조회 통합
-- 변경이력	:	

-- (K-TAMS)

-- EXEC P_FPInComeCalcDataPgm_FP건별조회_통합 '201609','ISR100','0000000001','','','00',0,36,'19000101','29991231'

/*========================================================*/
 @업적년월        VARCHAR(6),
 @보험사코드	  VARCHAR(6),
 @점포코드   	  VARCHAR(10),
 @증권번호		  VARCHAR(20),
 @사원코드		  VARCHAR(10),
 @작업구분	      VARCHAR(10),
 @시작회차		  INT,
 @종료회차		  INT,
 @계약시작일	  VARCHAR(8),
 @계약종료일	  VARCHAR(8)

	
AS
SET ANSI_WARNINGS OFF


BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

CREATE TABLE #최종결과 (
업적년월				VARCHAR(6)  NOT NULL, 
본부					VARCHAR(10)  NOT NULL,
지사					VARCHAR(10)  NOT NULL, 
지점					VARCHAR(10)  NOT NULL,  
사원번호				VARCHAR(10)  NOT NULL,
보험사코드				VARCHAR(10)  NOT NULL,
증권번호				VARCHAR(20)  NOT NULL,
회차					VARCHAR(20),
장단구분				VARCHAR(20),   
계약구분				VARCHAR(20),
사원명					VARCHAR(20),     
계약일자				VARCHAR(20),
도래회차				VARCHAR(20),
계약상태				VARCHAR(20),	
납입방법				VARCHAR(20),	
상품명					VARCHAR(200), 
보종코드				VARCHAR(20),
보험료					VARCHAR(30),
환산보험료				VARCHAR(30), 
환수보험료				VARCHAR(30), 
부활환산보험료			VARCHAR(30),
보험사지급액			VARCHAR(30), 
보험사환수액			VARCHAR(30),
보험사부활액			VARCHAR(30),
순서3					VARCHAR(30)
)
CREATE NONCLUSTERED INDEX BB_IDX ON #최종결과(업적년월, 본부, 지사, 지점, 사원번호, 보험사코드, 증권번호, 회차)



		IF @보험사코드 IN ('ISR000','ISR100','ISR101')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_교보생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR102')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_동부생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR103')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_동양생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR104')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_흥국생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR105')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_KDB생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR106')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_미래에셋생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR107')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_한화생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR108')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_삼성생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR109')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_AIA생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR110')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_알리안츠생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR111')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_신한생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR112')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_메트라이프생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR113')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_DGB생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR114')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_라이나생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR115')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_PCA생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR116')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_농협생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR117')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_현대라이프_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR118')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_ING생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR100','ISR119')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_KB생명_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR201')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_KB손보_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR202')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_동부화재_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR203')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_MG손보_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR204')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_AIG손보_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR205')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_메리츠화재_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR206')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_한화손보_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR207')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_현대해상_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR208')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_흥국화재_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR209')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_롯데손보_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR210')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_삼성화재_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END

		IF @보험사코드 IN ('ISR000','ISR200','ISR212')
		BEGIN
				INSERT #최종결과
				EXEC P_FPInComeCalcDataPgm_농협손보_조회 @업적년월, @점포코드, @증권번호, @사원코드, @작업구분, @시작회차, @종료회차, @계약시작일, @계약종료일
		END



		SELECT * FROM #최종결과 ORDER BY 순서3;

		

END

