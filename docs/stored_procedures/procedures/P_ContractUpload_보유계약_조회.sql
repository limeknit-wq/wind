-- =============================================
-- Author:		
-- Create date: 2017.02.02
-- Description:	보유계약 조회
-- EXEC P_ContractUpload_보유계약_조회 '0000000001',NULL,NULL,NULL,'ISR101',NULL,NULL,'19000101','20170203',NULL,'0','199','','','1',NULL,NULL,'','','','장기'
-- EXEC P_ContractUpload_보유계약_조회 '0000000001','','','','ISR101','','','19000101','20170203','','0','199','','','1','','','','','','장기'
-- select * from 계약마스터2V where 증권번호 = '216017000661'
-- select 월납P,* from 계약마스터 where 증권번호 = '216017000661'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_보유계약_조회]
 @점포코드				AS	NVARCHAR(10)

,@모집사원코드			AS	NVARCHAR(10)	= ''-- 모집인코드
,@수금사원코드			AS	NVARCHAR(10)	= ''-- 수금인코드
,@관리사원코드			AS	NVARCHAR(10)	= ''-- 수금인코드
,@보험사코드			AS	NVARCHAR(10)	-- 원수사코드

,@계약자명				AS	NVARCHAR(30)	= ''-- 계약자이름
,@피보험자명			AS	NVARCHAR(30)	= ''-- 피보험자

,@계약일자시작			AS	NVARCHAR(8)		= ''-- 보험시작일(FROM)
,@계약일자끝			AS	NVARCHAR(8)		= ''-- 보험시작일(TO)

,@증권번호				AS  NVARCHAR(40)	= ''-- 증권번호
,@연체시작				AS  SMALLINT		= ''-- 연체시작
,@연체끝				AS  SMALLINT		= ''-- 연체종료

,@접수상태				AS	NVARCHAR(10)	= ''-- 접수상태 (접수, 정산)
,@납방					AS	NVARCHAR(10)	= ''-- 납방(월납, 3월납, 6월납, 연납, 일시납) 
,@사원구분				AS	NVARCHAR(10)	= ''-- 모집인:D, 수금인:R, 계약관리자:O

,@구증권번호			AS  NVARCHAR(40)	= ''-- (구)증권번호
,@주민번호				AS  NVARCHAR(13)	= ''-- 주민번호

,@최종납입월도시작		AS	NVARCHAR(6)		= ''-- 최종월도 시작
,@최종납입월도끝		AS	NVARCHAR(6)		= ''-- 최종월도 끝

,@계약상태				AS	NVARCHAR(10)	= ''-- 계약상태
,@장기일반구분			AS	NVARCHAR(10)	= ''-- 장기일반구분
AS

DECLARE @업적년월		AS	NVARCHAR(6)		--수금 최종 반영월
,		@전월		AS	NVARCHAR(6)			--전월
,		@전전월		AS	NVARCHAR(6)			--전전월
,		@최종수금월		AS	NVARCHAR(6)		--최종 반영된 수금데이터 수금년월
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;


IF @계약일자시작 = '' OR @계약일자시작 = '%'
	SET @계약일자시작 = '19000101';
IF @계약일자끝 = '' OR @계약일자끝 = '%'
	SET @계약일자끝 = '99991231';

IF @최종납입월도시작 = '' OR @최종납입월도시작 = '%'
	SET @최종납입월도시작 = '190001';
IF @최종납입월도끝 = '' OR @최종납입월도끝 = '%'
	SET @최종납입월도끝 = '999912';

SELECT @업적년월 = MAX(업적년월) FROM 계약_수금마스터;
SET	@전월	= SUBSTRING(CONVERT(NVARCHAR(8),DATEADD(MONTH, -1, GETDATE())  , 112), 1, 6 );
SET	@전전월	= SUBSTRING(CONVERT(NVARCHAR(8),DATEADD(MONTH, -2, GETDATE())  , 112), 1, 6 );
--최종 반영된 수금데이터 수금년월
SELECT @최종수금월	=	MAX(ACCYYMM) 
FROM IS_COLLECTLIST
;
		
	select	isnull(s1.NM_CODE, '') as 접수정산, a.계약상태명 as 계약상태, a.계약상태_원수사, a.지사_계약상태명 as 계약상태_지사
		, b.본부명, b.지사명, b.지점명, b.팀명
		, a.증권번호, a.구증권번호, a.보험사코드, a.보험사명, a.계약자명, a.주피보험자명
		, a.원보험료 as 보험료, a.월납P, a.월납환산P, a.보험가입금액, a.총환산P, a.계약일자, a.최종납입월도, LM.최종입금일 as 최종납입일
		, (select 최종입금일 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 0)) as 당월입금일
		, (select 최종월도 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 0)) as 당월최종월도
		, (select 최종입금일 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 1)) as 전월입금일
		, (select 최종월도 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 1)) as 전월최종월도
		, (select 최종입금일 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 2)) as 전전월입금일
		, (select 최종월도 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 2)) as 전전월최종월도
		, a.납입주기 as 납입방법, a.최종납입회차 as 납입회차
		, CASE WHEN ISDATE(a.계약일자) = 1 
			THEN DATEDIFF(MM, a.계약일자, GETDATE()) + 1 
			ELSE 0
			END									AS 도래회차		--도래회차a.도래회차
		, isnull(s2.NM_CODE, '') as 보험종목, a.납기명 as 납입기간, a.보험기간, a.상품명, a.가상계좌, a.소멸일자
		, a.모집사용인코드 as 모집FP코드, a.모집사원코드, a.모집_사원명 as 모집사원명
		, a.관리사원코드, a.관리_사원명 as 관리사원명
		, a.수금사용인코드 as 수금FP코드, a.수금사원코드, a.수금_사원명 as 수금사원명
	
	from	계약마스터2V as a (NOLOCK)
			
			left outer join F_ORG_TopDown(@점포코드) as b on CASE @사원구분 WHEN  '0' then a.모집_직상점포
																			WHEN  '1' then a.수금_직상점포
																			WHEN  '2' then a.관리_직상점포
																			ELSE '0000000001' END
																			 = b.점포코드
			left outer join SY_HRCODE				 as s1 (NOLOCK)	on a.접수상태 = s1.CD_CODE and s1.CL_CODE = 'IS88'
			left outer join SY_HRCODE				 as s2 (NOLOCK)	on s2.CL_CODE = 'IS22' and a.보종코드 = s2.CD_CODE
			--2013.10.15
			LEFT OUTER JOIN	(--연체체크용 마지막 최종월도
							--(당월 데이터가 없는 경우 현재 수금 데이터중 최종입금일)
							SELECT	보험사코드		=	FN.보험사코드
							,		증권번호		=	FN.증권번호
							,		업적년월		=	MAX(FN.업적년월)
							,		최종월도		=	MAX(FN.최종월도)
							,		최종입금일		=	MAX(FN.최종입금일)		--입금일
							FROM	계약_수금마스터	FN
							WHERE	1=1
							GROUP BY FN.보험사코드, FN.증권번호
							)	LM
							ON   a.보험사코드 = LM.보험사코드 AND a.증권번호 = LM.증권번호

	WHERE	1=1

	AND		(CASE @장기일반구분 WHEN  '장기' THEN a.계약구분
							   WHEN  '일반' THEN a.계약구분
							   ELSE '1' END
							   =
			CASE @장기일반구분 WHEN  '장기' THEN '장기' 
							   WHEN  '일반' THEN '일반'
							   ELSE '1' END)


	--AND		CASE WHEN ISDATE(OC.CONTACTDT) = 1 THEN ISNULL(OC.CONTACTDT, '19000101') ELSE '19000101' END BETWEEN @계약일자시작 AND @계약일자끝
	
	AND		(CASE WHEN @계약일자시작 = '' OR @계약일자시작 = '%' THEN '1' ELSE a.계약일자 END ) 
		>=	(CASE WHEN @계약일자시작 = '' OR @계약일자시작 = '%' THEN '1' ELSE @계약일자시작 END ) 

	AND		(CASE WHEN @계약일자끝 = '' OR @계약일자끝 = '%' THEN '1' ELSE a.계약일자 END ) 
		<=	(CASE WHEN @계약일자끝 = '' OR @계약일자끝 = '%' THEN '1' ELSE @계약일자끝 END ) 

	AND		(CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'	THEN '1'
															ELSE
																	CASE @보험사코드 WHEN  'ISR100' THEN LEFT(a.보험사코드, 4)
																		 WHEN 'ISR200' THEN LEFT(a.보험사코드, 4)
																		 WHEN 'ISR000' THEN LEFT(a.보험사코드, 3)																	
																	ELSE a.보험사코드
																	END
															END) 
		=	(CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'	THEN '1'
															ELSE
																	CASE @보험사코드 WHEN  'ISR100' THEN LEFT(@보험사코드, 4)
																		 WHEN 'ISR200' THEN LEFT(@보험사코드, 4)
																		 WHEN 'ISR000' THEN LEFT(@보험사코드, 3)																	
																	ELSE @보험사코드
																	END
															END)

	AND		(CASE WHEN @증권번호 = '' OR @증권번호 = '%' THEN '1' ELSE a.증권번호 END ) 
		=	(CASE WHEN @증권번호 = '' OR @증권번호 = '%' THEN '1' ELSE @증권번호 END ) 

	AND		ISNULL(a.보종코드, '없음') IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','손재','손실','일시','기타')

	AND		ISNULL(a.계약자명, '') LIKE @계약자명 + '%'

	AND		ISNULL(a.주피보험자명, '') LIKE @피보험자명 + '%'
	
	-- 연체
	AND		CASE WHEN ISDATE(a.최종납입월도+'01') = 1 and isnull(a.최종납입월도,'190001') <> '190001'
			THEN
					CASE WHEN DATEDIFF(MONTH, CONVERT(DATETIME, a.최종납입월도+'01', 120), GETDATE()) < 0
					THEN 0
					ELSE DATEDIFF(MONTH, CONVERT(DATETIME, a.최종납입월도+'01', 120), GETDATE())
					END
			ELSE
					CASE WHEN DATEDIFF(MONTH, CONVERT(DATETIME, ISNULL(a.계약일자, '19000101'), 120), GETDATE()) < 0
					THEN 0
					ELSE DATEDIFF(MONTH, CONVERT(DATETIME, ISNULL(a.계약일자, '19000101'), 120), GETDATE())
					END
			END
			BETWEEN @연체시작 AND @연체끝

	--연체조건 추가 시 일시납 제외
	AND		CASE WHEN @연체시작 > 0 THEN a.납입주기 ELSE '1' END
		<>	CASE WHEN @연체시작 > 0 THEN '일시납' ELSE '0' END
		
	AND		(CASE WHEN @납방 = '' OR @납방 = '%' THEN '1' ELSE a.납입주기 END ) 
		=	(CASE WHEN @납방 = '' OR @납방 = '%' THEN '1' ELSE @납방 END ) 

	AND		(CASE WHEN @접수상태 = '' OR @접수상태 = '%' THEN '1' ELSE a.접수상태 END ) 
		=	(CASE WHEN @접수상태 = '' OR @접수상태 = '%' THEN '1' ELSE @접수상태 END ) 

	AND		(CASE WHEN @구증권번호 = '' THEN '1' ELSE a.구증권번호 END ) 
		=	(CASE WHEN @구증권번호 = '' THEN '1' ELSE @구증권번호 END ) 

	AND		ISNULL(a.계약자주민번호, '') LIKE @주민번호 + '%'
						
	AND		(CASE WHEN @관리사원코드 = '' OR @관리사원코드 = '%' THEN '1' ELSE a.관리사원코드 END ) 
		=	(CASE WHEN @관리사원코드 = '' OR @관리사원코드 = '%' THEN '1' ELSE @관리사원코드 END ) 

	AND		(CASE WHEN @모집사원코드 = '' OR @모집사원코드 = '%' THEN '1' ELSE a.모집사원코드 END ) 
		=	(CASE WHEN @모집사원코드 = '' OR @모집사원코드 = '%' THEN '1' ELSE @모집사원코드 END ) 

	AND		(CASE WHEN @수금사원코드 = '' OR @수금사원코드 = '%' THEN '1' ELSE a.수금사원코드 END ) 
		=	(CASE WHEN @수금사원코드 = '' OR @수금사원코드 = '%' THEN '1' ELSE @수금사원코드 END ) 

	AND		(CASE WHEN @계약상태 = '' OR @계약상태 = '%' THEN '1' ELSE a.계약상태_지사 END ) 
		=	(CASE WHEN @계약상태 = '' OR @계약상태 = '%' THEN '1' ELSE @계약상태 END ) 
	
	--2015.08.06 서기열 차장
	--2015.11.04 최종월도가 000000 인경우 추가
	AND		CASE WHEN ISNULL(a.최종납입월도, '') IN ('','000000') THEN '190001' ELSE a.최종납입월도 END BETWEEN @최종납입월도시작 AND @최종납입월도끝
	
	--사용시 타임오버 에러발생
	--ORDER BY BR.NO_SORT, OC.ORIGINEMPNO, OC.ISRCORPCD, OC.CONTACTDT DESC
	;

END
