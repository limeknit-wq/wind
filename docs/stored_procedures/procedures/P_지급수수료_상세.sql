
-- P_지급수수료_상세 '201605','','ADMIN'
-- select * from 지급수수료기초자료 where 마감년월 = '201603'
CREATE procedure [dbo].[P_지급수수료_상세]
	@업적년월				varchar(6)  = '',
	@점포코드				varchar(10) = '',
	@사원코드				varchar(6)  = '',
	@등록사원코드			varchar(20) = ''

as

DECLARE	@KAPPLY_YYMM	AS	NVARCHAR(6);
/**********************************************************************************************************************/
-- 1. 표준FP수수료
/**********************************************************************************************************************/
	--개편년월
	SELECT	@KAPPLY_YYMM = MAX(KAPPLY_YYMM)
	FROM	FAV5_STANDARD_APPLY
	WHERE	YN_USE = 'T'
	;


CREATE TABLE #결과_증번별(
	ACCYYMM			nvarchar(6)		NOT NULL,
	ACCITEMCODE		nvarchar(10)	NOT NULL,
	NO_EMP			nvarchar(10)	NOT NULL,
	SEQNO			bigint			IDENTITY(1,1) NOT NULL,
	CD_BRANCH		nvarchar(10)	NOT NULL,
	LONGSHORT_GB	nvarchar(10)	NOT NULL,
	CONTRACT_GB		nvarchar(10)	NOT NULL,
	ISRCORPCD		nvarchar(10)	NOT NULL,
	CONTACTNO		nvarchar(20)	NOT NULL,
	PAIDTIMES		smallint		NOT NULL,
	NM_KORNAME		nvarchar(30)	NOT NULL,
	DT_CONTRACT		nvarchar(8)		NOT NULL,
	NEXT_TIMES		smallint		NOT NULL DEFAULT ((0)),
	CONTRACT_ST		nvarchar(10)	NOT NULL,
	PAY_METHOD		nvarchar(10)	NOT NULL,
	INSUR_AND_CAR	nvarchar(100)	NOT NULL,
	BOJONG_CODE		nvarchar(10)	NOT NULL,
	MON_PREMIUM		numeric(18, 0)	NOT NULL DEFAULT ((0)),
	ADT_PREMIUM		numeric(18, 0)	NOT NULL DEFAULT ((0)),
	ISR_CHARGE		numeric(18, 0)	NOT NULL DEFAULT ((0)),
	DT_REORG		nvarchar(6)		NOT NULL,
	K_RATE			numeric(10, 4)	NOT NULL DEFAULT ((0)),
	A_RATE			numeric(10, 4)	NOT NULL DEFAULT ((0)),
	K_PREMIUM		numeric(18, 0)	NOT NULL DEFAULT ((0)),
	PAY_RATE		numeric(10, 4)	NOT NULL DEFAULT ((0)),
	DELAY_RATE		numeric(10, 4)	NOT NULL DEFAULT ((1)),
	PAY_CHARGE		numeric(18, 0)	NOT NULL DEFAULT ((0)),
	CD_PAYTYPE		nvarchar(10)	NOT NULL,
	YN_TARGET		nvarchar(1)		NOT NULL DEFAULT ('T'),
	NO_REGIST		nvarchar(10)	NOT NULL DEFAULT (N'ADMIN'),
	DT_REGIST		datetime		NOT NULL DEFAULT (getdate()),
	NO_MODIFY		nvarchar(10)	NOT NULL DEFAULT (N'ADMIN'),
	DT_MODIFY		datetime		NOT NULL DEFAULT (getdate()),
 PRIMARY KEY (ACCYYMM,ACCITEMCODE,NO_EMP,SEQNO))

CREATE TABLE #결과_항목별(
	ACCYYMM			nvarchar(6)		NOT NULL,
	CD_BRANCH		nvarchar(10)	NOT NULL,
	NO_EMP			nvarchar(10)	NOT NULL,
	ACCITEMCODE		nvarchar(10)	NOT NULL,
	SEQNO			bigint			IDENTITY(1,1) NOT NULL,
	ACCITEMNAME		nvarchar(30)	NOT NULL,
	NM_KORNAME		nvarchar(30)	NULL,
	REC_COUNT		smallint		NOT NULL DEFAULT ((0)),
	CVT_AMOUNT		numeric(18, 0)	NOT NULL DEFAULT ((0)),
	K_PREMIUM		numeric(18, 0)	NOT NULL DEFAULT ((0)),
	PAY_RATE		numeric(10, 4)	NOT NULL DEFAULT ((1)),
	CAL_AMOUNT		numeric(18, 0)	NOT NULL DEFAULT ((0)),
	ADD_AMOUNT		numeric(18, 0)	NOT NULL DEFAULT ((0)),
	PAY_AMOUNT		numeric(18, 0)	NOT NULL DEFAULT ((0)),
	TAX_YN			nvarchar(1)		NOT NULL DEFAULT ('T'),
	DDT_YN			nvarchar(1)		NOT NULL DEFAULT ('F'),
	CONTRACT_LIST	nvarchar(max)	NULL,
	USE_YN			nvarchar(1)		NOT NULL DEFAULT ('T'),
	NO_REGIST		nvarchar(10)	NOT NULL DEFAULT (N'ADMIN'),
	DT_REGIST		datetime		NOT NULL DEFAULT (getdate()),
	NO_MODIFY		nvarchar(10)	NOT NULL DEFAULT (N'ADMIN'),
	DT_MODIFY		datetime		NOT NULL DEFAULT (getdate()),
  PRIMARY KEY (ACCYYMM,CD_BRANCH,NO_EMP,ACCITEMCODE,SEQNO)
) 

-- 기초정보 가져오기 ----------------------------------------------------------------------------------------------------------------------------------------
select a.*, b.NM_CODE 원수사명  
  into #계약정보
  from FAV5_PREMIUM_PAYDATA_LONGSHORT a(nolock), SY_HRCODE b(nolock)		--지급수수료기초자료
 where a.ACCYYMM = @업적년월
   and a.ISRCORPCD = b.CD_CODE
   and b.CL_CODE = 'IS01'
   and a.YN_TARGET = 'T'
   and a.CD_BRANCH like @점포코드+'%'

select a.*, b.NM_CODE 원수사명  
  into #환수정보
  from FAV5_PREMIUM_RETURNDATA_LONGSHORT a(nolock), SY_HRCODE b(nolock)		--환수수수료기초자료
 where a.ACCYYMM = @업적년월
   and a.ISRCORPCD = b.CD_CODE
   and b.CL_CODE = 'IS01'
   and a.YN_TARGET = 'T'
   and a.CD_BRANCH like @점포코드+'%'

select a.*, b.NM_CODE 원수사명  
  into #수작업정보
  from FAV5_PREMIUM_PAYDATA_USERWORK a(nolock), SY_HRCODE b(nolock)			--수작업수수료기초자료
 where a.ACCYYMM = @업적년월
   and a.ISRCORPCD = b.CD_CODE
   and b.CL_CODE = 'IS01'
   and a.YN_TARGET = 'T'
   and a.CD_BRANCH like @점포코드+'%'
 	
select 사원코드, 사원명, 입사일자, 점포코드, 직위코드, 직책코드, 직책, 퇴직여부, 퇴직일자, 재직여부, 활동여부,
       회사코드,회사명, 채널, 채널명, 본부, 본부명, 사업단, 사업단명, 지사, 지사명, 지점, 지점명, 팀, 팀명
  into #사원정보
  from 사원마스터_시점별V (nolock)
 where 점포코드 like @점포코드+'%'
   and @업적년월 between 시작년월 and 종료년월

select a.*, b.NM_CODE as 원수사명
  into #계약정보_자동차
  from FAV5_PREMIUM_PAYDATA_CAR a(nolock), SY_HRCODE b(nolock)
 where a.accyymm   = @업적년월
   and a.ISRCORPCD = b.CD_CODE
   and b.CL_CODE   = 'IS01'
   and a.YN_TARGET = 'T'
   and a.CD_BRANCH like @점포코드+'%'

-- 규정
select * into #모집유지규정 from FAV5_PAYRATE_TABLE_F01 (nolock)		--	select * from FAV5_PAYRATE_TABLE_F01

-- 기초정보 가져오기 완료 -------------------------------------------------------------------------------------------------------------------------------------


-- F0101 모집(신계약)수수료 --
select a.ACCYYMM		AS 마감년월
	 , a.CD_BRANCH		AS 점포코드
	 , a.NO_EMP			AS 사원번호
	 , a.NM_KORNAME		AS 사원명
	 , a.ISRCORPCD		AS 보험사코드
	 , a.CONTACTNO		AS 증권번호
	 , a.PAIDTIMES		AS 회차			-- = 입금회차?
	 --, a.입금회차
	 , a.NEXT_TIMES		AS 도래회차
	 , a.CONTRACT_ST	AS 계약상태
	 , a.DT_CONTRACT	AS 계약일자
	 , a.INSUR_NAME		AS 상품명
	 , a.PAY_METHOD		AS 납입방법
	 , a.BOJONG_CODE	AS 보종코드
	 , a.MON_PREMIUM	AS 보험료
	 , a.ADT_PREMIUM	AS 환산보험료
	 , a.ISR_CHARGE		AS 보험사지급액
	 , a.CMMPAY_RATE	AS 공통지급율_일반일시납
	 , a.CMMPAY_AMOUNT	AS 공통지급액_일반일시납
	 , a.ADDPAY_RATE	AS 추가지급율_일반일시납
	 , a.ADDPAY_AMOUNT	AS 추가지급액_일반일시납
	 , ISNULL(a.CD_PAYTYPE,'')			AS 정산지급타입
	 , a.YN_TARGET						AS 정산대상여부
	 , ISNULL(
			CASE ISNULL(CONVERT(SMALLINT, a.PAIDTIMES ), 0)
	        WHEN 1	THEN b.RATE01 WHEN 2  THEN b.RATE02 WHEN 3  THEN b.RATE03 WHEN 4  THEN b.RATE04 WHEN 5  THEN b.RATE05
			WHEN 6	THEN b.RATE06 WHEN 7  THEN b.RATE07 WHEN 8  THEN b.RATE08 WHEN 9  THEN b.RATE09 WHEN 10 THEN b.RATE10
			WHEN 11 THEN b.RATE11 WHEN 12 THEN b.RATE12 WHEN 13 THEN b.RATE13 WHEN 14 THEN b.RATE14 WHEN 15 THEN b.RATE15
			WHEN 16 THEN b.RATE16 WHEN 17 THEN b.RATE17 WHEN 18 THEN b.RATE18 WHEN 19 THEN b.RATE19 WHEN 20 THEN b.RATE20
			WHEN 21 THEN b.RATE21 WHEN 22 THEN b.RATE22 WHEN 23 THEN b.RATE23 WHEN 24 THEN b.RATE24 WHEN 25 THEN b.RATE25
			WHEN 26 THEN b.RATE26 WHEN 27 THEN b.RATE27 WHEN 28 THEN b.RATE28 WHEN 29 THEN b.RATE29 WHEN 30 THEN b.RATE30
			WHEN 31 THEN b.RATE31 WHEN 32 THEN b.RATE32 WHEN 33 THEN b.RATE33 WHEN 34 THEN b.RATE34 WHEN 35 THEN b.RATE35
			WHEN 36 THEN b.RATE36 ELSE 0 END,
		0)								AS 지급율
	 , ISNULL(b.K_RATE,0)				AS 조정율
	 , ISNULL(b.DELAY_RATE,1)			AS 연체지급율
	 , 'F0101'							AS 수수료코드
	 , '모집(신계약)수수료'				AS 수수료명
	 , a.LONGSHORT_GB					AS 장단구분
	 , a.CONTRACT_GB					AS 계약구분
	 , ISNULL(b.KAPPLY_YYMM, '201401')	AS 개편년월
  into #모집수수료
  from #계약정보 a--, #모집유지규정 b
	left outer join #모집유지규정 b	on 	a.CD_PAYTYPE = b.CD_PAYTYPE and a.ISRCORPCD = b.ISRCORPCD
 where 1=1		--a.ISRCORPCD = b.ISRCORPCD
   and a.LONGSHORT_GB = 'S01'
   and a.BOJONG_CODE <> '일시'
   --and a.CD_PAYTYPE = b.CD_PAYTYPE
   and a.PAIDTIMES = 1
   and a.CONTRACT_GB = 'C01'
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE c where c.CD_DEPT = a.CD_BRANCH and c.ACCITEMCODE = 'F0101' and c.APPLY_YN = 'T')
   and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')


   /* 점포코드 맞추기 
   select * from  FAV5_ACCOUNT_ITEM_DEFINE a, 점포마스터 b where a.CD_DEPT = b.과거조직코드
   update a set cd_dept = b.점포코드 from  FAV5_ACCOUNT_ITEM_DEFINE a, 점포마스터 b where a.CD_DEPT = b.과거조직코드
    
   select * from FAV5_ACCOUNT_BRANCH_CONFIG
   
   select * from  FAV5_ACCOUNT_BRANCH_CONFIG a, 점포마스터 b where a.CD_DEPT = b.과거조직코드
   update a set cd_dept = b.점포코드 from  FAV5_ACCOUNT_BRANCH_CONFIG a, 점포마스터 b where a.CD_DEPT = b.과거조직코드
   */

-- 유지수수료 F0102 계약관리수수료I --
select a.ACCYYMM		AS 마감년월
	 , a.CD_BRANCH		AS 점포코드
	 , a.NO_EMP			AS 사원번호
	 , a.NM_KORNAME		AS 사원명
	 , a.ISRCORPCD		AS 보험사코드
	 , a.CONTACTNO		AS 증권번호
	 , a.PAIDTIMES		AS 회차			-- = 입금회차?
	 --, a.입금회차
	 , a.NEXT_TIMES		AS 도래회차
	 , a.CONTRACT_ST	AS 계약상태
	 , a.DT_CONTRACT	AS 계약일자
	 , a.INSUR_NAME		AS 상품명
	 , a.PAY_METHOD		AS 납입방법
	 , a.BOJONG_CODE	AS 보종코드
	 , a.MON_PREMIUM	AS 보험료
	 , a.ADT_PREMIUM	AS 환산보험료
	 , a.ISR_CHARGE		AS 보험사지급액
	 , a.CMMPAY_RATE	AS 공통지급율_일반일시납
	 , a.CMMPAY_AMOUNT	AS 공통지급액_일반일시납
	 , a.ADDPAY_RATE	AS 추가지급율_일반일시납
	 , a.ADDPAY_AMOUNT	AS 추가지급액_일반일시납
	 , ISNULL(a.CD_PAYTYPE,'')		AS 정산지급타입
	 , a.YN_TARGET		AS 정산대상여부
	 , ISNULL(
			CASE ISNULL(CONVERT(SMALLINT, a.PAIDTIMES ), 0)
	        WHEN 1	THEN b.RATE01 WHEN 2  THEN b.RATE02 WHEN 3  THEN b.RATE03 WHEN 4  THEN b.RATE04 WHEN 5  THEN b.RATE05
			WHEN 6	THEN b.RATE06 WHEN 7  THEN b.RATE07 WHEN 8  THEN b.RATE08 WHEN 9  THEN b.RATE09 WHEN 10 THEN b.RATE10
			WHEN 11 THEN b.RATE11 WHEN 12 THEN b.RATE12 WHEN 13 THEN b.RATE13 WHEN 14 THEN b.RATE14 WHEN 15 THEN b.RATE15
			WHEN 16 THEN b.RATE16 WHEN 17 THEN b.RATE17 WHEN 18 THEN b.RATE18 WHEN 19 THEN b.RATE19 WHEN 20 THEN b.RATE20
			WHEN 21 THEN b.RATE21 WHEN 22 THEN b.RATE22 WHEN 23 THEN b.RATE23 WHEN 24 THEN b.RATE24 WHEN 25 THEN b.RATE25
			WHEN 26 THEN b.RATE26 WHEN 27 THEN b.RATE27 WHEN 28 THEN b.RATE28 WHEN 29 THEN b.RATE29 WHEN 30 THEN b.RATE30
			WHEN 31 THEN b.RATE31 WHEN 32 THEN b.RATE32 WHEN 33 THEN b.RATE33 WHEN 34 THEN b.RATE34 WHEN 35 THEN b.RATE35
			WHEN 36 THEN b.RATE36 ELSE 0 END
	   , 0)										AS 지급율
	 , ISNULL(b.K_RATE,0)						AS 조정율
	 , ISNULL(b.DELAY_RATE,1)					AS 연체지급율
	 , 'F0102'									AS 수수료코드
	 , '계약관리수수료I'						AS 수수료명
	 , a.LONGSHORT_GB							AS 장단구분
	 , a.CONTRACT_GB							AS 계약구분
	 , ISNULL(b.KAPPLY_YYMM, '201401')			AS 개편년월
  into #유지수수료
  from #계약정보 a		--, #모집유지규정 b
  left outer join #모집유지규정 b	on 	a.CD_PAYTYPE = b.CD_PAYTYPE and a.ISRCORPCD = b.ISRCORPCD
 where 1=1		--a.ISRCORPCD = b.ISRCORPCD
   and a.LONGSHORT_GB = 'S01'
   and a.BOJONG_CODE <> '일시'
   --and a.CD_PAYTYPE = b.CD_PAYTYPE
   --and a.PAIDTIMES <> 1
   AND a.PAIDTIMES BETWEEN 2 AND 36
   and a.CONTRACT_GB = 'C02'
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE c  where c.CD_DEPT = a.CD_BRANCH and c.ACCITEMCODE = 'F0102' and c.APPLY_YN = 'T')
   and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')

-- 유지수수료_엑셀 F0103 계약관리수수료II --
SELECT a.ACCYYMM		AS 마감년월
     , a.CD_BRANCH		AS 점포코드
	 , a.NO_EMP			AS 사원번호
	 , a.NM_KORNAME		AS 사원명
	 , a.ISRCORPCD		AS 보험사코드
	 , a.CONTACTNO		AS 증권번호
	 , a.PAIDTIMES		AS 회차
	 , a.PAY_GB			AS 계약구분
	 , a.SEQNO
	 , a.DT_CONTRACT	AS 계약일자
	 , a.PAY_METHOD		AS 납입방법
	 , a.INSUR_NAME		AS 상품명
	 , a.BOJONG_CODE	AS 보종코드
	 , a.MON_PREMIUM	AS 보험료
	 , a.ADT_PREMIUM	AS 환산보험료
	 , a.SELF_CHARGE	AS 지급액
	 , a.YN_TARGET		AS 지급구분
	 , 'F0103'			AS 수수료코드
	 , '계약관리수수료II' AS 수수료명
  INTO #유지수수료_엑셀 
  FROM #수작업정보 a 
 WHERE ACCYYMM = @업적년월
   and a.PAY_GB = 'C02'
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F0103' and APPLY_YN = 'T')
   and isnull((select YN_ACCOUNT from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH),'T') = 'T'

-- 성과수수료 F0104 성과수수료(건별) --
select a.ACCYYMM		AS 마감년월
	 , a.CD_BRANCH		AS 점포코드
	 , a.NO_EMP			AS 사원번호
	 , a.NM_KORNAME		AS 사원명
	 , a.ISRCORPCD		AS 보험사코드
	 , a.CONTACTNO		AS 증권번호
	 , a.PAIDTIMES		AS 회차			-- = 입금회차?
	 --, a.입금회차
	 , a.NEXT_TIMES		AS 도래회차
	 , a.CONTRACT_ST	AS 계약상태
	 , a.DT_CONTRACT	AS 계약일자
	 , a.INSUR_NAME		AS 상품명
	 , a.PAY_METHOD		AS 납입방법
	 , a.BOJONG_CODE	AS 보종코드
	 , a.MON_PREMIUM	AS 보험료
	 , a.ADT_PREMIUM	AS 환산보험료
	 , a.ISR_CHARGE		AS 보험사지급액
	 , a.CMMPAY_RATE	AS 공통지급율_일반일시납
	 , a.CMMPAY_AMOUNT	AS 공통지급액_일반일시납
	 , a.ADDPAY_RATE	AS 추가지급율_일반일시납
	 , a.ADDPAY_AMOUNT	AS 추가지급액_일반일시납
	 , ISNULL(a.CD_PAYTYPE,'')		AS 정산지급타입
	 , a.YN_TARGET		AS 정산대상여부
	 , ISNULL(b.RATE01_SUNGGA,0)	AS 지급율
	 , ISNULL(b.K_RATE,0)			AS 조정율
	 , ISNULL(b.DELAY_RATE,1)		AS 연체지급율
	 , 'F0104'						AS 수수료코드
	 , '성과수수료(건별)'			AS 수수료명
	 , CASE WHEN b.YN_OVERPREMIUM = 'T'
			THEN FLOOR(ISNULL(b.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0))
			ELSE
				CASE WHEN FLOOR(ISNULL(b.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0)) > ISNULL(a.MON_PREMIUM, 0)
					 THEN ISNULL(a.MON_PREMIUM, 0)
					 ELSE FLOOR(ISNULL(b.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0))
				END
	   END as 적용환산
	 , a.LONGSHORT_GB	AS 장단구분
	 , a.CONTRACT_GB	AS 계약구분
	 , ISNULL(b.KAPPLY_YYMM, '201401') as 개편년월
  into #성과수수료      
  from #계약정보 a		--, #모집유지규정 b
  left outer join #모집유지규정 b	on 	a.CD_PAYTYPE = b.CD_PAYTYPE and a.ISRCORPCD = b.ISRCORPCD
 where 1=1		--a.ISRCORPCD = b.ISRCORPCD
   and a.LONGSHORT_GB = 'S01'
   and a.BOJONG_CODE <> '일시'
   --and a.CD_PAYTYPE = b.CD_PAYTYPE
   and a.PAIDTIMES = 1
   and a.CONTRACT_GB = 'C01'
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F0104' and APPLY_YN = 'T')
   --and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')
   and isnull((select YN_ACCOUNT from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH),'T') = 'T'

-- 선지급수수료 F0105 선지급수수료 --
select a.ACCYYMM		AS 마감년월
	 , a.CD_BRANCH		AS 점포코드
	 , a.NO_EMP			AS 사원번호
	 , a.NM_KORNAME		AS 사원명
	 , a.ISRCORPCD		AS 보험사코드
	 , a.CONTACTNO		AS 증권번호
	 , a.PAIDTIMES		AS 회차			-- = 입금회차?
	 --, a.입금회차
	 , a.NEXT_TIMES		AS 도래회차
	 , a.CONTRACT_ST	AS 계약상태
	 , a.DT_CONTRACT	AS 계약일자
	 , a.INSUR_NAME		AS 상품명
	 , a.PAY_METHOD		AS 납입방법
	 , a.BOJONG_CODE	AS 보종코드
	 , a.MON_PREMIUM	AS 보험료
	 , a.ADT_PREMIUM	AS 환산보험료
	 , a.ISR_CHARGE		AS 보험사지급액
	 , a.CMMPAY_RATE	AS 공통지급율_일반일시납
	 , a.CMMPAY_AMOUNT	AS 공통지급액_일반일시납
	 , a.ADDPAY_RATE	AS 추가지급율_일반일시납
	 , a.ADDPAY_AMOUNT	AS 추가지급액_일반일시납
	 , ISNULL(a.CD_PAYTYPE,'')		AS 정산지급타입
	 , a.YN_TARGET		AS 정산대상여부
	 , ISNULL(b.RATE01_PREPAY,0)	AS 지급율
	 , ISNULL(b.K_RATE,0)			AS 조정율
	 , ISNULL(b.DELAY_RATE,1)		AS 연체지급율
	 , 'F0105'			AS 수수료코드
	 , '선지급수수료'	AS 수수료명
	 , CASE WHEN b.YN_OVERPREMIUM = 'T'
			THEN FLOOR(ISNULL(b.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0))
			ELSE
				CASE WHEN FLOOR(ISNULL(b.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0)) > ISNULL(a.MON_PREMIUM, 0)
					 THEN ISNULL(a.MON_PREMIUM, 0)
					 ELSE FLOOR(ISNULL(b.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0))
				END
	   END as 적용환산
	 , a.LONGSHORT_GB	AS 장단구분
	 , a.CONTRACT_GB	AS 계약구분
	 , ISNULL(b.KAPPLY_YYMM, '201401') AS 개편년월
  into #선지급수수료      
  from #계약정보 a		--, #모집유지규정 b
  left outer join #모집유지규정 b	on 	a.CD_PAYTYPE = b.CD_PAYTYPE and a.ISRCORPCD = b.ISRCORPCD
 where 1=1		--a.ISRCORPCD = b.ISRCORPCD
   and a.LONGSHORT_GB = 'S01'
   and a.BOJONG_CODE <> '일시'
   --and a.CD_PAYTYPE = b.CD_PAYTYPE
   and a.PAIDTIMES = 1
   and a.CONTRACT_GB = 'C01'
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F0105' and APPLY_YN = 'T')
   and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')

-- 표준 FP 수수료 --
SELECT a.ACCYYMM		AS 마감년월
	 , a.CD_BRANCH		AS 점포코드
	 , a.NO_EMP			AS 사원번호
	 , MAX(a.NM_KORNAME)	AS 사원명
	 , a.ISRCORPCD		AS 보험사코드
	 , a.CONTACTNO		AS 증권번호
	 , MAX(a.PAIDTIMES) AS 회차
	 , left(MAX(a.DT_CONTRACT),6)		AS 계약일자
	 , @KAPPLY_YYMM			AS 적용년월
	 , MAX(ISNULL(a.ADT_PREMIUM, 0))	AS 환산보험료
	 , MAX(ISNULL(c.K_RATE, 0))			AS 조정율
	 , MAX(CASE WHEN c.YN_OVERPREMIUM = 'T'		     
		        THEN FLOOR(ISNULL(c.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0))
		 	    ELSE
				 	  CASE WHEN FLOOR(ISNULL(c.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0)) > ISNULL(a.MON_PREMIUM, 0)
						   THEN ISNULL(a.MON_PREMIUM, 0)
						   ELSE FLOOR(ISNULL(c.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0))
					  END 
			END)		AS 적용환산
	 , '유지'			AS 상태
 INTO #표준FP_이력
 FROM #계약정보 a, #사원정보 b, FAV5_PAYRATE_TABLE_F01	c(nolock)
WHERE a.ACCYYMM = @업적년월
  and a.NO_EMP = b.사원코드
  and c.CD_DEPT	 = '0000000001'		-- A000001
  and a.CD_PAYTYPE = c.CD_PAYTYPE
  and a.PAIDTIMES = 1
  and a.LONGSHORT_GB = 'S01'
  and a.BOJONG_CODE <> '일시'
  and a.YN_TARGET = 'T'
  and ISNULL(b.활동여부,'T') = 'T'	--표준활동
GROUP BY a.ACCYYMM, a.CD_BRANCH, a.NO_EMP, a.ISRCORPCD, a.CONTACTNO

	--기 등록된 대상건 이력 삭제
	DELETE	RD
	FROM	FAV5_STANDARD_PAYHIS				RD	(NOLOCK)
			--LEFT OUTER JOIN 점포마스터			BR	ON	RD.CD_BRANCH = BR.점포코드
			--LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드
			--LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드
			LEFT OUTER JOIN (SELECT * FROM F_ORG_TopDown_과거시점조직연동('0000000001',@업적년월))	DD ON RD.CD_BRANCH = DD.점포코드

	WHERE	ACCYYMM = @업적년월
	AND		KAPPLY_YYMM = @KAPPLY_YYMM

	--등록된 데이터가 있는지 한번더 체크
	UPDATE	RD
	SET		RD.PAIDTIMES		= TT.회차
	,		RD.ACCYYMM			= TT.마감년월
	,		RD.KAPPLY_YYMM		= TT.적용년월
	,		RD.ADT_PREMIUM		= TT.환산보험료
	,		RD.K_RATE			= TT.조정율
	,		RD.K_PREMIUM		= TT.적용환산
	,		RD.CONTRACT_ST		= TT.상태

	,		RD.NO_MODIFY		= @등록사원코드
	,		RD.DT_MODIFY		= GETDATE()

	FROM	FAV5_STANDARD_PAYHIS	RD	WITH(NOLOCK)
			INNER JOIN #표준FP_이력	TT	ON	RD.CD_BRANCH = TT.점포코드
										AND RD.NO_EMP = TT.사원번호
										AND RD.ISRCORPCD = TT.보험사코드
										AND RD.CONTACTNO = TT.증권번호

	--추가건
	INSERT INTO FAV5_STANDARD_PAYHIS(
				CD_BRANCH,	NO_EMP,		ISRCORPCD,		CONTACTNO,
				PAIDTIMES,	ACCYYMM,	KAPPLY_YYMM,	ADT_PREMIUM,
				K_RATE,		K_PREMIUM,	CONTRACT_ST,	RTN_ACCYYMM,

				NO_REGIST,	DT_REGIST,	NO_MODIFY,		DT_MODIFY )

	SELECT		T.점포코드,	T.사원번호,	T.보험사코드,	T.증권번호,
				T.회차,		T.마감년월,	@KAPPLY_YYMM,	T.환산보험료,
				T.조정율,	T.적용환산,	T.상태,			NULL AS RTN_ACCYYMM,
				
				@등록사원코드,	GETDATE(),	@등록사원코드,	GETDATE()

	FROM		#표준FP_이력							T
				LEFT OUTER JOIN FAV5_STANDARD_PAYHIS	RD	ON	RD.CD_BRANCH = T.점포코드
														AND RD.NO_EMP = T.사원번호
														AND RD.ISRCORPCD = T.보험사코드
														AND RD.CONTACTNO = T.증권번호
	WHERE		RD.CONTACTNO IS NULL

-- 표준 FP 결과 F0208 표준FP수수료 --
SELECT  마감년월,
		점포코드,
		사원번호,
		MAX(사원명)		AS 사원명,
		max(적용년월)	AS 적용년월, 
		count(증권번호) AS 건수,
		sum(적용환산)	AS 적용환산,
        FLOOR(ISNULL(DBO.UFN_GET_VALUE_F0208_PREMIUM_SUM_V5(max(적용년월), ISNULL(SUM(ISNULL(적용환산, 0)), 0),ISNULL(SUM(ISNULL(적용환산, 0)), 0)), 0)) AS 지급액,
	    'F0208'			AS 수수료코드,
		'표준FP수수료' as 수수료명
  INTO #표준FP수수료
  FROM #표준FP_이력
 GROUP BY 마감년월, 점포코드, 사원번호


-- 일반/화재/일시납 수수료 F0301 일반/화재/일시납 --
SELECT a.ACCYYMM		AS 마감년월
	 , a.CD_BRANCH		AS 점포코드
	 , a.NO_EMP			AS 사원번호
	 , a.NM_KORNAME		AS 사원명
	 , a.ISRCORPCD		AS 보험사코드
	 , a.CONTACTNO		AS 증권번호
	 , a.PAIDTIMES		AS 회차			-- = 입금회차?
	 --, a.입금회차
	 , a.NEXT_TIMES		AS 도래회차
	 , a.CONTRACT_ST	AS 계약상태
	 , a.DT_CONTRACT	AS 계약일자
	 , a.INSUR_NAME		AS 상품명
	 , a.PAY_METHOD		AS 납입방법
	 , a.BOJONG_CODE	AS 보종코드
	 , a.MON_PREMIUM	AS 보험료
	 , a.ADT_PREMIUM	AS 환산보험료
	 , a.ISR_CHARGE		AS 보험사지급액
	 , a.CMMPAY_RATE	AS 공통지급율_일반일시납
	 , a.CMMPAY_AMOUNT	AS 공통지급액_일반일시납
	 , a.ADDPAY_RATE	AS 추가지급율_일반일시납
	 , a.ADDPAY_AMOUNT	AS 추가지급액_일반일시납
	 , a.CD_PAYTYPE		AS 정산지급타입
	 , a.YN_TARGET		AS 정산대상여부
	 , a.CMMPAY_RATE + a.ADDPAY_RATE	AS 지급율
	 , 0				AS 조정율
	 , 1				AS 연체지급율
	 , 'F0301'			AS 수수료코드
	 , '일반/화재/일시납'				AS 수수료명
	 ,  0				AS 적용환산
	 , a.CMMPAY_AMOUNT + a.ADDPAY_AMOUNT	AS 지급액
	 , a.LONGSHORT_GB	AS 장단구분
	 , a.CONTRACT_GB	AS 계약구분
  INTO #일반화재일시납수수료
  FROM #계약정보 a
 WHERE 1=1
   and (a.LONGSHORT_GB = 'S02' or a.BOJONG_CODE = '일시')
   --and a.PAIDTIMES = 1
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F0301' and APPLY_YN = 'T')
   and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')

-- 자동차수수료 F0403 자동차수수료--
SELECT	a.ACCYYMM	AS 마감년월
	  , a.CD_BRANCH	AS 점포코드
	  , a.NO_EMP	AS 사원번호
	  , a.NM_KORNAME	AS 사원명
	  , a.ISRCORPCD	AS 보험사코드
	  , a.CONTACTNO	AS 증권번호
	  , a.PAIDTIMES	AS 회차
	  , 'S03'		AS 장단구분
	  , a.CONTRACT_GB	AS 계약구분
	  , a.YOUNGSU_DT	AS 영수일자
	  , ''			AS 계약상태
	  , a.MULGUN_GRADE	AS 용도구분
	  , a.CAR_NUMBER	AS 차량번호
	  , '자일'			AS 보종코드
	  , a.MON_PREMIUM	AS 보험료
	  , a.MON_PREMIUM	AS 환산보험료
	  , ISNULL(a.JABO_RECRUIT, 0) + ISNULL(a.JABO_OVERRIDE, 0)	AS 조정환산
	  , ISNULL(a.PAY_RATE, 0) + ISNULL(a.RST_RATE, 0)			AS 지급율
	  , 0			AS 연체지급율
	  ,	ISNULL(a.PAY_CHARGE, 0) + ISNULL(a.RST_CHARGE, 0)		AS 지급액
	  ,	''			AS 정산지급타입
	  , a.YN_TARGET	AS 정산대상여부
	  , 'F0403'		AS 수수료코드
	  , '자동차수수료'	AS 수수료명
  into #자동차수수료
  FROM #계약정보_자동차 a (nolock)	
 WHERE a.CONTRACT_GB IN ('C01','C02','C03','C04','C05','C09')	--IS74(계약구분)
   and a.YN_TARGET = 'T'
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F0403' and isnull(APPLY_YN,'T') = 'T')
   and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')

-- 환수수수료 F3001 환수수수료--
SELECT	a.ACCYYMM		AS 마감년월
	  , a.CD_BRANCH		AS 점포코드
	  , a.NO_EMP		AS 사원번호
	  , a.NM_KORNAME	AS 사원명
	  , a.ISRCORPCD		AS 보험사코드
	  , a.CONTACTNO		AS 증권번호
	  , a.PAIDTIMES + 1 AS 회차
	  , a.LONGSHORT_GB	AS 장단구분
	  ,	a.CONTRACT_GB	AS 계약구분
	  , a.DT_CONTRACT	AS 계약일자
	  , ISNULL(a.PAY_METHOD, '월납') AS 납입방법
	  , a.INSUR_NAME	AS 상품명
	  ,	ISNULL(a.BOJONG_CODE, '없음') AS 보종코드
	  ,	ISNULL(a.MON_PREMIUM, 0)	AS 보험료
	  , ISNULL(a.RETURN_CVTP, 0)	AS 환산보험료
	  ,	ISNULL(a.ISR_RETURN, 0)		AS 원수사환수액
	  ,	ISNULL(b.KAPPLY_YYMM, '201401') AS 개편년월
	  ,	CASE WHEN a.CONTRACT_GB = '감액' THEN 0
			 ELSE CASE WHEN a.BOJONG_CODE = '일반'
					   THEN	ISNULL(d.GNR_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,a.ISRCORPCD, a.CONTACTNO)
					   ELSE CASE WHEN a.BOJONG_CODE = '일시' OR a.PAY_METHOD = '일시납'
							     THEN ISNULL(d.ONE_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,a.ISRCORPCD, a.CONTACTNO)
							     ELSE DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,a.ISRCORPCD, a.CONTACTNO)
		END END END		AS 적용환산
	  ,	ISNULL(CASE ISNULL(CONVERT(SMALLINT, a.PAIDTIMES), 0) + 1
			    WHEN 1	THEN c.RATE01 WHEN 2  THEN c.RATE02 WHEN 3  THEN c.RATE03 WHEN 4  THEN c.RATE04 WHEN 5  THEN c.RATE05
				WHEN 6	THEN c.RATE06 WHEN 7  THEN c.RATE07 WHEN 8  THEN c.RATE08 WHEN 9  THEN c.RATE09 WHEN 10 THEN c.RATE10
				WHEN 11 THEN c.RATE11 WHEN 12 THEN c.RATE12 WHEN 13 THEN c.RATE13 WHEN 14 THEN c.RATE14 WHEN 15 THEN c.RATE15
				WHEN 16 THEN c.RATE16 WHEN 17 THEN c.RATE17 WHEN 18 THEN c.RATE18 WHEN 19 THEN c.RATE19 WHEN 20 THEN c.RATE20
				WHEN 21 THEN c.RATE21 WHEN 22 THEN c.RATE22 WHEN 23 THEN c.RATE23 WHEN 24 THEN c.RATE24 WHEN 25 THEN c.RATE25
				WHEN 26 THEN c.RATE26 WHEN 27 THEN c.RATE27 WHEN 28 THEN c.RATE28 WHEN 29 THEN c.RATE29 WHEN 30 THEN c.RATE30
				WHEN 31 THEN c.RATE31 WHEN 32 THEN c.RATE32 WHEN 33 THEN c.RATE33 WHEN 34 THEN c.RATE34 WHEN 35 THEN c.RATE35
				WHEN 36 THEN c.RATE36
				ELSE 1
				END, 1) AS 지급율
	  ,	0				AS 연체지급율
	  , CASE WHEN a.CONTRACT_GB = '감액' THEN 0
			 ELSE CASE WHEN a.BOJONG_CODE = '일반'
					   THEN	ISNULL(d.GNR_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,a.ISRCORPCD, a.CONTACTNO)
					   ELSE CASE WHEN a.BOJONG_CODE = '일시' OR a.PAY_METHOD = '일시납'
							     THEN ISNULL(d.ONE_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,a.ISRCORPCD, a.CONTACTNO)
							     ELSE DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,a.ISRCORPCD, a.CONTACTNO)
		END END END *
		ISNULL(CASE ISNULL(CONVERT(SMALLINT, a.PAIDTIMES), 0) + 1
			    WHEN 1	THEN c.RATE01 WHEN 2  THEN c.RATE02 WHEN 3  THEN c.RATE03 WHEN 4  THEN c.RATE04 WHEN 5  THEN c.RATE05
				WHEN 6	THEN c.RATE06 WHEN 7  THEN c.RATE07 WHEN 8  THEN c.RATE08 WHEN 9  THEN c.RATE09 WHEN 10 THEN c.RATE10
				WHEN 11 THEN c.RATE11 WHEN 12 THEN c.RATE12 WHEN 13 THEN c.RATE13 WHEN 14 THEN c.RATE14 WHEN 15 THEN c.RATE15
				WHEN 16 THEN c.RATE16 WHEN 17 THEN c.RATE17 WHEN 18 THEN c.RATE18 WHEN 19 THEN c.RATE19 WHEN 20 THEN c.RATE20
				WHEN 21 THEN c.RATE21 WHEN 22 THEN c.RATE22 WHEN 23 THEN c.RATE23 WHEN 24 THEN c.RATE24 WHEN 25 THEN c.RATE25
				WHEN 26 THEN c.RATE26 WHEN 27 THEN c.RATE27 WHEN 28 THEN c.RATE28 WHEN 29 THEN c.RATE29 WHEN 30 THEN c.RATE30
				WHEN 31 THEN c.RATE31 WHEN 32 THEN c.RATE32 WHEN 33 THEN c.RATE33 WHEN 34 THEN c.RATE34 WHEN 35 THEN c.RATE35
				WHEN 36 THEN c.RATE36
				ELSE 1
				END, 1) * -1	AS 지급액
	  , a.CD_PAYTYPE	AS 정산지급타입
	  , a.YN_TARGET		AS 정산대상여부
	  , 'F3001'			AS 수수료코드
	  , '환수수수료'	AS 수수료명
  into #환수수수료
  FROM #환수정보			a
	   LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01		b WITH(NOLOCK) ON a.CD_PAYTYPE = b.CD_PAYTYPE
	   LEFT OUTER JOIN FAV5_RETURNRATE_TABLE_F30	c WITH(NOLOCK) ON a.CD_PAYTYPE = c.CD_PAYTYPE
	   LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG	    d WITH(NOLOCK) ON a.CD_BRANCH  = d.CD_DEPT
 WHERE a.ACCYYMM = @업적년월
   AND a.LONGSHORT_GB = 'S01'
   AND a.BOJONG_CODE <> '일시'
   AND a.CONTRACT_GB = 'C08'
   AND a.YN_TARGET = 'T'

-- 환수수수료_엑셀 F3002 환수수수료(수작업) --
SELECT	a.ACCYYMM		AS 마감년월
	  , a.CD_BRANCH		AS 점포코드
	  , a.NO_EMP		AS 사원번호
	  , a.NM_KORNAME	AS 사원명
	  , a.ISRCORPCD		AS 보험사코드
	  , a.CONTACTNO		AS 증권번호
	  , a.PAIDTIMES		AS 회차
	  , 0				AS 도래회차
	  , ''				AS 장단구분
	  ,	a.PAY_GB		AS 계약구분
	  , a.DT_CONTRACT	AS 계약일자
	  , a.PAY_METHOD	AS 납입방법
	  , a.INSUR_NAME	AS 상품명
	  ,	a.BOJONG_CODE	AS 보종코드
	  ,	ISNULL(a.MON_PREMIUM, 0)	AS 보험료
	  , ISNULL(a.ADT_PREMIUM, 0)	AS 환수보험료
	  ,	0							AS 원수사환수액
	  ,	ISNULL(b.KAPPLY_YYMM, '201401') AS 개편년월
	  ,	0							AS 적용환수
	  ,	0							AS 지급율
	  ,	0							AS 연체지급율
	  , ISNULL(a.SELF_CHARGE, 0)	AS 지급액
	  , ISNULL(b.CD_PAYTYPE, '')	AS 정산지급타입
	  , a.YN_TARGET					AS 정산대상여부
	  , 'F3002'						AS 수수료코드
	  , '환수수수료(수작업)'		AS 수수료명
  INTO #환수수수료_엑셀
  FROM #수작업정보			a
	   LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE		e	WITH(NOLOCK)	ON	a.ISRCORPCD = e.ISRCORPCD AND a.CONTACTNO = e.CONTACTNO
	   LEFT OUTER JOIN #모집유지규정				b					ON 	e.CD_PAYTYPE = b.CD_PAYTYPE
	   LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG	    d	WITH(NOLOCK)	ON  a.CD_BRANCH  = d.CD_DEPT
 WHERE a.ACCYYMM = @업적년월
   AND a.YN_TARGET = 'T'
   AND a.PAY_GB = 'C08'
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F2001' and isnull(APPLY_YN,'T') = 'T')
   and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')

-- F3005 일반/화재/일시납 환수
SELECT a.ACCYYMM		AS 마감년월
	 , a.CD_BRANCH		AS 점포코드
	 , a.NO_EMP			AS 사원번호
	 , a.NM_KORNAME		AS 사원명
	 , a.ISRCORPCD		AS 보험사코드
	 , a.CONTACTNO		AS 증권번호
	 , a.PAIDTIMES		AS 회차			-- = 입금회차?
	 --, a.입금회차
	 , 0				AS 도래회차
	 , ''				AS 계약상태
	 , a.DT_CONTRACT	AS 계약일자
	 , a.INSUR_NAME		AS 상품명
	 , a.PAY_METHOD		AS 납입방법
	 , a.BOJONG_CODE	AS 보종코드
	 , a.MON_PREMIUM	AS 보험료
	 , a.RETURN_CVTP	AS 환산보험료
	 , a.ISR_RETURN		AS 보험사지급액
	 , a.CD_PAYTYPE		AS 정산지급타입
	 , a.YN_TARGET		AS 정산대상여부
	 , CASE WHEN a.BOJONG_CODE = '일시'
			THEN d.ONE_RETURN_RATE	--일시납환수율
			ELSE d.GNR_RETURN_RATE	--일반화재환수율
			END			AS 지급율
	 , 0				AS 연체지급율
	 , 'F3005'			AS 수수료코드
	 , '일반/화재 환수'				AS 수수료명
	 ,  0				AS 적용환산
	 , FLOOR(ISNULL(a.BEFORPAY_TOTAL, 0) * 
			ISNULL(CASE WHEN a.BOJONG_CODE = '일시'
					THEN d.ONE_RETURN_RATE	--일시납환수율
					ELSE d.GNR_RETURN_RATE	--일반화재환수율
					END, 0))		AS 지급액
	 , a.LONGSHORT_GB				AS 장단구분
	 , ''							AS 계약구분
  INTO #일반화재일시납환수수수료
  FROM #환수정보 a
	LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG	    d WITH(NOLOCK) ON a.CD_BRANCH  = d.CD_DEPT
 WHERE 1=1
   and (a.LONGSHORT_GB = 'S02' or a.BOJONG_CODE = '일시')
   AND a.CONTRACT_GB = 'C08'
   --and a.PAIDTIMES = 1
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F3005' and APPLY_YN = 'T')
   and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')

-- F3015 표준FP수수료환수 (1) --
--기 등록된 대상건 이력 환수로 업데이트
	UPDATE	PH
	SET		PH.CONTRACT_ST	= '환수'
	,		PH.RTN_ACCYYMM	= @업적년월	--2016.02.26

	,		PH.NO_MODIFY	= @등록사원코드
	,		PH.DT_MODIFY	= GETDATE()

	FROM	FAV5_STANDARD_PAYHIS							PH	WITH(NOLOCK)	
			INNER JOIN #환수정보							RD	WITH(NOLOCK)	ON	PH.ISRCORPCD = RD.ISRCORPCD AND PH.CONTACTNO = RD.CONTACTNO
			--시점별 조직에서
			LEFT OUTER JOIN #사원정보						HU	WITH(NOLOCK)	ON	PH.NO_EMP = HU.사원코드
			LEFT OUTER JOIN (select * from F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월)) B ON HU.팀 = B.팀
			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	ON	PH.CD_BRANCH = BC.CD_DEPT
					
	WHERE	RD.ACCYYMM = @업적년월
	AND		RD.LONGSHORT_GB = 'S01'
	AND		RD.PAIDTIMES BETWEEN 0 AND 4
	AND		RD.CONTRACT_GB = 'C08'
	AND		RD.YN_TARGET = 'T'
	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'
	AND		(len(@사원코드)=0 OR RD.NO_EMP = @사원코드)
	AND     B.점포코드 IS NOT NULL

-- F3015 표준FP수수료환수 (2) --
SELECT  @업적년월							AS 마감년월,
		A.CD_BRANCH							AS 점포코드,
		A.NO_EMP							AS 사원번호,
		MAX(HU.사원명)						AS 사원명,
		A.ISRCORPCD							AS 보험사코드,
		MAX(A.CONTACTNO)					AS 증권번호,
		MAX(A.PAIDTIMES)					AS 회차,
		COUNT(A.CONTACTNO)					AS 건수,
		ISNULL(SUM(A.ADT_PREMIUM), 0)		AS 적용환산,
        FLOOR(ISNULL(DBO.UFN_GET_VALUE_F3015_PREMIUM_SUM_V5(max(A.KAPPLY_YYMM), ISNULL(SUM(ISNULL(A.K_PREMIUM, 0)), 0),ISNULL(SUM(ISNULL(A.K_PREMIUM, 0)), 0)), 0)) AS 지급액1,
		0									AS 지급액2,
	    'F0208'			AS 수수료코드,
		'표준FP수수료' as 수수료명
  INTO #표준FP환수_이력
  FROM FAV5_STANDARD_PAYHIS		A
		INNER JOIN (
					--환수건 과거 지급년월
					SELECT	DISTINCT PH.ACCYYMM, PH.NO_EMP
					FROM	FAV5_STANDARD_PAYHIS					PH	WITH(NOLOCK)	
							INNER JOIN #환수정보					RT	ON	PH.ISRCORPCD = RT.ISRCORPCD AND PH.CONTACTNO = RT.CONTACTNO
		
					WHERE	RT.ACCYYMM = @업적년월
					AND		RT.PAIDTIMES BETWEEN 0 AND 4
					AND		RT.LONGSHORT_GB = 'S01'
					AND		RT.CONTRACT_GB = 'C08'
					AND		RT.YN_TARGET = 'T'
					)	RT	ON	A.ACCYYMM = RT.ACCYYMM AND A.NO_EMP = RT.NO_EMP
		--2016.02.26			
		LEFT OUTER JOIN (
						SELECT	CD_BRANCH
						,		NO_EMP
						,		ISRCORPCD
						,		CONTACTNO
						FROM	FAV5_STANDARD_PAYHIS
						WHERE	CONTRACT_ST = '환수'
						--AND		CONVERT(NVARCHAR(6), DT_MODIFY, 112) < @CUR_DATE
						--2016.02.26
						AND		RTN_ACCYYMM < @업적년월
						)	EP	ON	A.CD_BRANCH = EP.CD_BRANCH AND A.NO_EMP = EP.NO_EMP AND A.ISRCORPCD = EP.ISRCORPCD AND A.CONTACTNO = EP.CONTACTNO
		LEFT OUTER JOIN #사원정보						HU	WITH(NOLOCK)	ON	A.NO_EMP = HU.사원코드
	WHERE	EP.CONTACTNO IS NULL
	AND HU.사원코드 IS NOT NULL
 GROUP BY A.CD_BRANCH, A.NO_EMP, A.ISRCORPCD, A.KAPPLY_YYMM

 ---- F3015 표준FP수수료환수 (3) 
 --	유지, 부활만
INSERT INTO #표준FP환수_이력(
			마감년월		,점포코드		,사원번호
		   ,사원명			,보험사코드		,증권번호
		   ,회차			,건수			,적용환산
		   ,지급액1		    ,지급액2		,수수료코드		,수수료명 )
SELECT		@업적년월
,			PH.CD_BRANCH
,			PH.NO_EMP
,			MAX(HU.사원명)
,			PH.ISRCORPCD
,			MAX(PH.CONTACTNO)
,			MAX(PH.PAIDTIMES)	
,			0				AS 건수
,			0				AS 적용환산
,			0				AS 지급액1
,			FLOOR(ISNULL(DBO.UFN_GET_VALUE_F3015_PREMIUM_SUM_V5(PH.KAPPLY_YYMM, ISNULL(SUM(ISNULL(PH.K_PREMIUM, 0)), 0), ISNULL(SUM(ISNULL(PH.K_PREMIUM, 0)), 0)), 0))		AS 지급액2
,			'F0208'			AS 수수료코드
,			'표준FP수수료'	AS 수수료명
FROM	FAV5_STANDARD_PAYHIS	PH	WITH(NOLOCK)
		LEFT OUTER JOIN #사원정보						HU	WITH(NOLOCK)	ON	PH.NO_EMP = HU.사원코드
--2015.05.21
		INNER JOIN (
						--환수건 과거 지급년월
						SELECT	DISTINCT PH.ACCYYMM, PH.NO_EMP
						FROM	FAV5_STANDARD_PAYHIS					PH	WITH(NOLOCK)	
								INNER JOIN #환수정보					RT	WITH(NOLOCK)	ON	PH.ISRCORPCD = RT.ISRCORPCD AND PH.CONTACTNO = RT.CONTACTNO

						WHERE	RT.ACCYYMM = @업적년월
						AND		RT.PAIDTIMES BETWEEN 0 AND 4
						AND		RT.LONGSHORT_GB = 'S01'
						AND		RT.CONTRACT_GB = 'C08'
						AND		RT.YN_TARGET = 'T'
						)	RT	ON	PH.ACCYYMM = RT.ACCYYMM AND PH.NO_EMP = RT.NO_EMP
WHERE	PH.CONTRACT_ST IN ('유지', '부활')
GROUP BY PH.CD_BRANCH, PH.NO_EMP,PH.ISRCORPCD, PH.KAPPLY_YYMM


-- F3015 표준FP수수료환수 (4) --
SELECT  마감년월,
		점포코드,
		사원번호,
		MAX(사원명)		AS 사원명,
		SUM(건수)		AS 건수,
		SUM(적용환산)	AS 적용환산,
        FLOOR(ISNULL(SUM(지급액2), 0) - ISNULL(SUM(지급액1), 0)) AS 지급액,
	    'F0208'			AS 수수료코드,
		'표준FP수수료' as 수수료명
  INTO #표준FP환수수수료
  FROM #표준FP환수_이력
 GROUP BY 마감년월, 점포코드, 사원번호



-- F3016_자동차수수료환수
SELECT	a.ACCYYMM		AS 마감년월
	  , a.CD_BRANCH		AS 점포코드
	  , a.NO_EMP		AS 사원번호
	  , a.NM_KORNAME	AS 사원명
	  , a.ISRCORPCD		AS 보험사코드
	  , a.CONTACTNO		AS 증권번호
	  , a.PAIDTIMES		AS 회차
	  , 0				AS 도래회차
	  , 'S03'			AS 장단구분
	  , a.CONTRACT_GB	AS 계약구분
	  , a.YOUNGSU_DT	AS 영수일자
	  , ''				AS 계약상태
	  , a.MULGUN_GRADE	AS 용도구분
	  , a.CAR_NUMBER	AS 차량번호
	  , '자일'			AS 보종코드
	  , ISNULL(a.MON_PREMIUM, 0)								AS 보험료
	  , ISNULL(a.MON_PREMIUM, 0)								AS 환수보험료
	  , ISNULL(a.PAY_CHARGE, 0) + ISNULL(a.RST_CHARGE, 0)		AS 조정환수
	  , 0				AS 지급율
	  , 0				AS 연체지급율
	  ,	ISNULL(a.PAY_CHARGE, 0) + ISNULL(a.RST_CHARGE, 0)		AS 지급액
	  ,	''				AS 정산지급타입
	  , a.YN_TARGET		AS 정산대상여부
	  , 'F3016'			AS 수수료코드
	  , '자동차수수료 환수'	AS 수수료명
  into #자동차환수수수료
  FROM #계약정보_자동차 a (nolock)	
 WHERE a.CONTRACT_GB IN ('C06','C07','C08')	--IS74(계약구분)
   and a.YN_TARGET = 'T'
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F0403' and isnull(APPLY_YN,'T') = 'T')
   and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')

-- 부활수수료 F2001 부활수수료--
SELECT	a.ACCYYMM		AS 마감년월
	  , a.CD_BRANCH		AS 점포코드
	  , a.NO_EMP		AS 사원번호
	  , a.NM_KORNAME	AS 사원명
	  , a.ISRCORPCD		AS 보험사코드
	  , a.CONTACTNO		AS 증권번호
	  , a.PAIDTIMES		AS 회차
	  , 0				AS 도래회차
	  , a.LONGSHORT_GB	AS 장단구분
	  ,	''				AS 계약구분
	  , a.DT_CONTRACT	AS 계약일자
	  , ISNULL(a.PAY_METHOD, '월납') AS 납입방법
	  , a.INSUR_NAME	AS 상품명
	  ,	a.BOJONG_CODE	AS 보종코드
	  ,	ISNULL(a.MON_PREMIUM, 0)	AS 보험료
	  , ISNULL(a.REPAY_CVTP, 0)		AS 부활보험료
	  ,	ISNULL(a.ISR_REPAY, 0)		AS 원수사부활액
	  ,	ISNULL(b.KAPPLY_YYMM, '201401') AS 개편년월
	  ,	ISNULL(a.LAST_RETURN, 0)	AS 적용부활
	  ,	ISNULL(b.REPAY_RATE, 0)		AS 지급율
	  ,	1							AS 연체지급율		--부활건은 연체율 적용 안함
	  , FLOOR(ISNULL(a.LAST_RETURN, 0))				AS 지급액
	  , ISNULL(b.CD_PAYTYPE, '')	AS 정산지급타입
	  , a.YN_TARGET					AS 정산대상여부
	  , 'F2001'						AS 수수료코드
	  , '부활수수료'				AS 수수료명
  INTO #부활수수료
  FROM FAV5_PREMIUM_REPAYDATA_LONGSHORT			a WITH(NOLOCK)
	   LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE		e	WITH(NOLOCK)	ON	a.ISRCORPCD = e.ISRCORPCD AND a.CONTACTNO = e.CONTACTNO
	   LEFT OUTER JOIN #모집유지규정				b					ON 	e.CD_PAYTYPE = b.CD_PAYTYPE
	   LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG	    d	WITH(NOLOCK)	ON  a.CD_BRANCH  = d.CD_DEPT
 WHERE a.ACCYYMM = @업적년월
   AND a.YN_TARGET = 'T'
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F2001' and isnull(APPLY_YN,'T') = 'T')
   and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')

-- 부활수수료_엑셀 F2002 부활수수료(수작업) --
SELECT	a.ACCYYMM		AS 마감년월
	  , a.CD_BRANCH		AS 점포코드
	  , a.NO_EMP		AS 사원번호
	  , a.NM_KORNAME	AS 사원명
	  , a.ISRCORPCD		AS 보험사코드
	  , a.CONTACTNO		AS 증권번호
	  , a.PAIDTIMES		AS 회차
	  , 0				AS 도래회차
	  , ''				AS 장단구분
	  ,	''				AS 계약구분
	  , a.DT_CONTRACT	AS 계약일자
	  , ISNULL(a.PAY_METHOD, '월납') AS 납입방법
	  , a.INSUR_NAME	AS 상품명
	  ,	a.BOJONG_CODE	AS 보종코드
	  ,	ISNULL(a.MON_PREMIUM, 0)	AS 보험료
	  , ISNULL(a.ADT_PREMIUM, 0)	AS 부활보험료
	  ,	0							AS 원수사부활액
	  ,	ISNULL(b.KAPPLY_YYMM, '201401') AS 개편년월
	  ,	0							AS 적용부활
	  ,	0							AS 지급율
	  ,	0							AS 연체지급율
	  , ISNULL(a.SELF_CHARGE, 0)	AS 지급액
	  , ISNULL(b.CD_PAYTYPE, '')	AS 정산지급타입
	  , a.YN_TARGET					AS 정산대상여부
	  , 'F2002'						AS 수수료코드
	  , '부활수수료(수작업)'		AS 수수료명
  INTO #부활수수료_엑셀
  FROM #수작업정보			a
	   LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE		e	WITH(NOLOCK)	ON	a.ISRCORPCD = e.ISRCORPCD AND a.CONTACTNO = e.CONTACTNO
	   LEFT OUTER JOIN #모집유지규정				b					ON 	e.CD_PAYTYPE = b.CD_PAYTYPE
	   LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG	    d	WITH(NOLOCK)	ON  a.CD_BRANCH  = d.CD_DEPT
 WHERE a.ACCYYMM = @업적년월
   AND a.YN_TARGET = 'T'
   AND a.PAY_GB = 'C09'
   and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F2001' and isnull(APPLY_YN,'T') = 'T')
   and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')


-- F4001_신인정착지원수수료
SELECT a.ACCYYMM				AS 마감년월
	 , d.NC_CD_DEPT				AS 점포코드
	 , d.NC_NO_EMP				AS 사원번호
	 , d.NC_NM_KORNAME			AS 사원명
	 , ISNULL(SUM(
				CASE WHEN e.YN_OVERPREMIUM = 'T'
				THEN FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0) *	CASE d.PAY_MONTH
																				WHEN '1' THEN NP.RATE01
																				WHEN '2' THEN NP.RATE02
																				WHEN '3' THEN NP.RATE03
																				WHEN '4' THEN NP.RATE04
																				WHEN '5' THEN NP.RATE05
																				WHEN '6' THEN NP.RATE06
																				ELSE 0
																				END)
				ELSE
						CASE WHEN FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0)) > ISNULL(a.MON_PREMIUM, 0)
						THEN ISNULL(a.MON_PREMIUM, 0) *	CASE d.PAY_MONTH
															WHEN '1' THEN NP.RATE01
															WHEN '2' THEN NP.RATE02
															WHEN '3' THEN NP.RATE03
															WHEN '4' THEN NP.RATE04
															WHEN '5' THEN NP.RATE05
															WHEN '6' THEN NP.RATE06
															ELSE 0
															END
						ELSE FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0) *	CASE d.PAY_MONTH
																						WHEN '1' THEN NP.RATE01
																						WHEN '2' THEN NP.RATE02
																						WHEN '3' THEN NP.RATE03
																						WHEN '4' THEN NP.RATE04
																						WHEN '5' THEN NP.RATE05
																						WHEN '6' THEN NP.RATE06
																						ELSE 0
																						END)
						END
				END
				), 0)		AS CAL_AMOUNT
	 ,ISNULL(SUM(
					CASE WHEN e.YN_OVERPREMIUM = 'T'
					THEN FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0) *	CASE d.PAY_MONTH
																					WHEN '1' THEN NP.RATE01
																					WHEN '2' THEN NP.RATE02
																					WHEN '3' THEN NP.RATE03
																					WHEN '4' THEN NP.RATE04
																					WHEN '5' THEN NP.RATE05
																					WHEN '6' THEN NP.RATE06
																					ELSE 0
																					END)
					ELSE
							CASE WHEN FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0)) > ISNULL(a.MON_PREMIUM, 0)
							THEN ISNULL(a.MON_PREMIUM, 0) *	CASE d.PAY_MONTH
																WHEN '1' THEN NP.RATE01
																WHEN '2' THEN NP.RATE02
																WHEN '3' THEN NP.RATE03
																WHEN '4' THEN NP.RATE04
																WHEN '5' THEN NP.RATE05
																WHEN '6' THEN NP.RATE06
																ELSE 0
																END
							ELSE FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0) *	CASE d.PAY_MONTH
																							WHEN '1' THEN NP.RATE01
																							WHEN '2' THEN NP.RATE02
																							WHEN '3' THEN NP.RATE03
																							WHEN '4' THEN NP.RATE04
																							WHEN '5' THEN NP.RATE05
																							WHEN '6' THEN NP.RATE06
																							ELSE 0
																							END)
							END
					END
					), 0)		AS PAY_AMOUNT

	 , 'F4001'					AS 수수료코드
	 , '정착지원수수료'			AS 수수료명
 INTO #신인정착지원수수료
 FROM #계약정보 a
		INNER JOIN		FAV5_NEWCOMER_PREMIUM			d	(NOLOCK)	ON	d.PAY_YYMM = @업적년월 AND a.CD_BRANCH = d.NC_CD_DEPT AND a.NO_EMP = d.NC_NO_EMP
		LEFT OUTER JOIN #모집유지규정					e	(NOLOCK)	ON 	a.CD_PAYTYPE = e.CD_PAYTYPE and a.ISRCORPCD = e.ISRCORPCD
		LEFT OUTER JOIN FAV5_INTRO_NEWCOMER_PAY_TABLE	NP	(NOLOCK)	ON	a.CD_BRANCH = NP.CD_DEPT AND d.CD_PAYTYPE = NP.CD_PAYTYPE
		LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01			c	(NOLOCK)	ON	 a.CD_PAYTYPE = c.CD_PAYTYPE
WHERE a.ACCYYMM = @업적년월
  and a.PAIDTIMES = 1
  and a.LONGSHORT_GB = 'S01'
  and a.YN_TARGET = 'T'
  and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F2001' and isnull(APPLY_YN,'T') = 'T')
  and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')
  AND d.PAY_YYMM = @업적년월

GROUP BY a.ACCYYMM, d.NC_CD_DEPT , d.NC_NO_EMP, d.NC_NM_KORNAME


-- F4002_도입수수료
SELECT a.ACCYYMM				AS 마감년월
	 , d.DP_CD_DEPT				AS 점포코드
	 , d.DP_NO_EMP				AS 사원번호
	 , MAX(b.사원명)			AS 사원명
	 , ISNULL(SUM(
				CASE WHEN e.YN_OVERPREMIUM = 'T'
				THEN FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0) *	CASE d.PAY_MONTH
																				WHEN '1' THEN NP.RATE01
																				WHEN '2' THEN NP.RATE02
																				WHEN '3' THEN NP.RATE03
																				WHEN '4' THEN NP.RATE04
																				WHEN '5' THEN NP.RATE05
																				WHEN '6' THEN NP.RATE06
																				ELSE 0
																				END)
				ELSE
						CASE WHEN FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0)) > ISNULL(a.MON_PREMIUM, 0)
						THEN ISNULL(a.MON_PREMIUM, 0) *	CASE d.PAY_MONTH
															WHEN '1' THEN NP.RATE01
															WHEN '2' THEN NP.RATE02
															WHEN '3' THEN NP.RATE03
															WHEN '4' THEN NP.RATE04
															WHEN '5' THEN NP.RATE05
															WHEN '6' THEN NP.RATE06
															ELSE 0
															END
						ELSE FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0) *	CASE d.PAY_MONTH
																						WHEN '1' THEN NP.RATE01
																						WHEN '2' THEN NP.RATE02
																						WHEN '3' THEN NP.RATE03
																						WHEN '4' THEN NP.RATE04
																						WHEN '5' THEN NP.RATE05
																						WHEN '6' THEN NP.RATE06
																						ELSE 0
																						END)
						END
				END
				), 0)		AS CAL_AMOUNT
	 ,ISNULL(SUM(
					CASE WHEN e.YN_OVERPREMIUM = 'T'
					THEN FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0) *	CASE d.PAY_MONTH
																					WHEN '1' THEN NP.RATE01
																					WHEN '2' THEN NP.RATE02
																					WHEN '3' THEN NP.RATE03
																					WHEN '4' THEN NP.RATE04
																					WHEN '5' THEN NP.RATE05
																					WHEN '6' THEN NP.RATE06
																					ELSE 0
																					END)
					ELSE
							CASE WHEN FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0)) > ISNULL(a.MON_PREMIUM, 0)
							THEN ISNULL(a.MON_PREMIUM, 0) *	CASE d.PAY_MONTH
																WHEN '1' THEN NP.RATE01
																WHEN '2' THEN NP.RATE02
																WHEN '3' THEN NP.RATE03
																WHEN '4' THEN NP.RATE04
																WHEN '5' THEN NP.RATE05
																WHEN '6' THEN NP.RATE06
																ELSE 0
																END
							ELSE FLOOR(ISNULL(e.K_RATE, 0) * ISNULL(a.ADT_PREMIUM, 0) *	CASE d.PAY_MONTH
																							WHEN '1' THEN NP.RATE01
																							WHEN '2' THEN NP.RATE02
																							WHEN '3' THEN NP.RATE03
																							WHEN '4' THEN NP.RATE04
																							WHEN '5' THEN NP.RATE05
																							WHEN '6' THEN NP.RATE06
																							ELSE 0
																							END)
							END
					END
					), 0)		AS PAY_AMOUNT

	 , 'F4002'					AS 수수료코드
	 , '도입양성수수료'			AS 수수료명
 INTO #도입양성수수료
 FROM #계약정보 a
		INNER JOIN		FAV5_INTRODUCT_PREMIUM			d	(NOLOCK)	ON	d.PAY_YYMM = @업적년월 AND a.CD_BRANCH = d.NC_CD_DEPT AND a.NO_EMP = d.NC_NO_EMP
		LEFT OUTER JOIN #모집유지규정					e				ON 	a.CD_PAYTYPE = e.CD_PAYTYPE and a.ISRCORPCD = e.ISRCORPCD
		LEFT OUTER JOIN FAV5_INTRO_NEWCOMER_PAY_TABLE	NP	(NOLOCK)	ON	a.CD_BRANCH = NP.CD_DEPT AND d.CD_PAYTYPE = NP.CD_PAYTYPE
		LEFT OUTER JOIN #사원정보						b				ON 	d.DP_NO_EMP = b.사원코드
		LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01			c	(NOLOCK)	ON	a.CD_PAYTYPE = c.CD_PAYTYPE
WHERE a.ACCYYMM = @업적년월
  and a.PAIDTIMES = 1
  and a.LONGSHORT_GB = 'S01'
  and a.YN_TARGET = 'T'
  and exists (select 'x' from FAV5_ACCOUNT_ITEM_DEFINE   where CD_DEPT = a.CD_BRANCH and ACCITEMCODE = 'F2001' and isnull(APPLY_YN,'T') = 'T')
  and exists (select 'x' from FAV5_ACCOUNT_BRANCH_CONFIG where CD_DEPT = a.CD_BRANCH and YN_ACCOUNT = 'T')
  AND d.PAY_YYMM = @업적년월

GROUP BY a.ACCYYMM, d.DP_CD_DEPT , d.DP_NO_EMP

-- 수수료 결과 (증번별) ----------------------------------------------------------------------------------------------------------------------------------------------
-- 모집/유지/성과/선지급 --
INSERT   #결과_증번별
		(ACCYYMM,		CD_BRANCH,		NO_EMP,			NM_KORNAME,		ISRCORPCD,	
		 CONTACTNO,		PAIDTIMES,		LONGSHORT_GB,	CONTRACT_GB,	ACCITEMCODE, 
		 DT_CONTRACT,	NEXT_TIMES,		CONTRACT_ST,	PAY_METHOD,		INSUR_AND_CAR,
		 BOJONG_CODE,	MON_PREMIUM,	ADT_PREMIUM,	ISR_CHARGE,		DT_REORG,		
		 K_RATE,		K_PREMIUM,
		 PAY_RATE,		DELAY_RATE,		PAY_CHARGE,
		 CD_PAYTYPE,	YN_TARGET)
SELECT	 마감년월,		점포코드,		사원번호,		사원명,			보험사코드,
		 증권번호,		회차,			장단구분,		계약구분,		수수료코드, 
		 계약일자,		도래회차,		계약상태,		납입방법,		상품명,
		 보종코드,		보험료,			환산보험료,		보험사지급액,	개편년월,
		 조정율,		/*FLOOR(case 계약상태 
						when 'C1' then 환산보험료 * 조정율
						when 'D1' then 환산보험료 * 조정율 
						else 0 end) 적용환산,*/
						
						(CASE WHEN FT.YN_OVERPREMIUM = 'T'			--보험료초과가능여부
										THEN FLOOR(ISNULL(조정율, 0) * ISNULL(환산보험료, 0))
										ELSE
												CASE WHEN FLOOR(ISNULL(조정율, 0) * ISNULL(환산보험료, 0)) > ISNULL(보험료, 0)
												THEN ISNULL(보험료, 0)
												ELSE FLOOR(ISNULL(조정율, 0) * ISNULL(환산보험료, 0))
												END
										END)	적용환산,
						
         지급율,		연체지급율,		FLOOR(case 계약상태 
										when 'C1' then 환산보험료 * 조정율 * 지급율
										when 'D1' then 환산보험료 * 조정율 * 지급율 * 연체지급율 
										else 환산보험료 * 조정율 * 지급율 end) 지급액,
		 정산지급타입,	정산대상여부
  FROM	 #모집수수료
	LEFT OUTER JOIN #모집유지규정			FT	WITH(NOLOCK)	ON	정산지급타입 = FT.CD_PAYTYPE		--FT.CD_DEPT = @FA_DEPTCD
 UNION ALL
SELECT	 마감년월,		점포코드,		사원번호,		사원명,			보험사코드, 
		 증권번호,		회차,			장단구분,		계약구분,		수수료코드,
		 계약일자,		도래회차,		계약상태,		납입방법,		상품명,
		 보종코드,		보험료,			환산보험료,		보험사지급액,	개편년월,
		 조정율,		(CASE WHEN FT.YN_OVERPREMIUM = 'T'			--보험료초과가능여부
										THEN FLOOR(ISNULL(조정율, 0) * ISNULL(환산보험료, 0))
										ELSE
												CASE WHEN FLOOR(ISNULL(조정율, 0) * ISNULL(환산보험료, 0)) > ISNULL(보험료, 0)
												THEN ISNULL(보험료, 0)
												ELSE FLOOR(ISNULL(조정율, 0) * ISNULL(환산보험료, 0))
												END
										END)	적용환산,
		 지급율,		연체지급율,		FLOOR(case 계약상태 
										when 'C1' then 환산보험료 * 조정율 * 지급율
										when 'D1' then 환산보험료 * 조정율 * 지급율 * 연체지급율 
										else 환산보험료 * 조정율 * 지급율 end) 지급액,
		 정산지급타입,	정산대상여부
  FROM   #유지수수료 
	LEFT OUTER JOIN #모집유지규정			FT	WITH(NOLOCK)	ON	정산지급타입 = FT.CD_PAYTYPE		--FT.CD_DEPT = @FA_DEPTCD
 UNION ALL
SELECT	 마감년월,		점포코드,		사원번호,		사원명,			보험사코드, 
		 증권번호,		회차,			장단구분,		계약구분,		수수료코드,
		 계약일자,		도래회차,		계약상태,		납입방법,		상품명,
		 보종코드,		보험료,			환산보험료,		보험사지급액,	개편년월,
		 조정율,		적용환산,
		 지급율,		연체지급율,		FLOOR(case 계약상태 
										when 'C1' then 적용환산 * 지급율
										when 'D1' then 적용환산 * 지급율 * 연체지급율
										else 적용환산 * 지급율 end) 지급액,
		 정산지급타입,	정산대상여부
  FROM	 #성과수수료
 UNION ALL
SELECT	 마감년월,		점포코드,		사원번호,		사원명,			보험사코드, 
		 증권번호,		회차,			장단구분,		계약구분,		수수료코드, 
		 계약일자,		도래회차,		계약상태,		납입방법,		상품명,
		 보종코드,		보험료,			환산보험료,		보험사지급액,	개편년월,
		 조정율,		적용환산,
		 지급율,		연체지급율,		FLOOR(case 계약상태 
										when 'C1' then 적용환산 * 지급율
										when 'D1' then 적용환산 * 지급율 * 연체지급율 
										else 적용환산 * 지급율 end) 지급액,
	     정산지급타입,	정산대상여부 
  FROM	 #선지급수수료

-- 유지_엑셀 --	select * from #유지수수료_엑셀
INSERT   #결과_증번별
		(ACCYYMM,		CD_BRANCH,		NO_EMP,			NM_KORNAME,		ISRCORPCD,		CONTACTNO, 
		 PAIDTIMES,		LONGSHORT_GB,	CONTRACT_GB,	ACCITEMCODE,	DT_CONTRACT,	NEXT_TIMES, 
		 CONTRACT_ST,	PAY_METHOD,		INSUR_AND_CAR,	BOJONG_CODE,	MON_PREMIUM,	ADT_PREMIUM,
		 ISR_CHARGE,	DT_REORG,		K_RATE,			K_PREMIUM,		PAY_RATE,		DELAY_RATE,
		 PAY_CHARGE,	CD_PAYTYPE,		YN_TARGET)
SELECT	 마감년월,		점포코드,		사원번호,		사원명,			보험사코드,		증권번호,
		 회차,			'S01',			계약구분,		수수료코드,		계약일자,		0,
		 '',			'',				상품명,			보종코드,		보험료,			환산보험료,
		 0,				'' as 개편일자, 0,				0,				0,				0,
		 지급액,		'',				지급구분  
  FROM	 #유지수수료_엑셀

-- 일반/화재/일시납 --
INSERT   #결과_증번별
		(ACCYYMM,		CD_BRANCH,		NO_EMP,			NM_KORNAME,		ISRCORPCD,		CONTACTNO,
		 PAIDTIMES,		LONGSHORT_GB,	CONTRACT_GB,	ACCITEMCODE,	DT_CONTRACT,	NEXT_TIMES,
		 CONTRACT_ST,	PAY_METHOD,		INSUR_AND_CAR,	BOJONG_CODE,	MON_PREMIUM,	ADT_PREMIUM,
		 ISR_CHARGE,	DT_REORG,		K_RATE,			K_PREMIUM,		PAY_RATE,		DELAY_RATE,
		 PAY_CHARGE,	CD_PAYTYPE,		YN_TARGET)
SELECT	 마감년월,		점포코드,		사원번호,		사원명,			보험사코드,		증권번호,
		 회차,			장단구분,		계약구분,		수수료코드,		계약일자,		도래회차,
		 계약상태,		납입방법,		상품명,			보종코드,		보험료,			환산보험료,
		 보험사지급액,	'',				조정율,			적용환산,		지급율,			연체지급율,
		 지급액,		정산지급타입,	정산대상여부 
FROM	 #일반화재일시납수수료

-- 자동차 --
INSERT  #결과_증번별
	   (ACCYYMM,		CD_BRANCH,		NO_EMP,			NM_KORNAME,		ISRCORPCD,
		CONTACTNO,		PAIDTIMES,		LONGSHORT_GB,	CONTRACT_GB,	ACCITEMCODE,
		DT_CONTRACT,	NEXT_TIMES,		CONTRACT_ST,	PAY_METHOD,		INSUR_AND_CAR,
		BOJONG_CODE,	MON_PREMIUM,	ADT_PREMIUM,	ISR_CHARGE,		DT_REORG,
		K_RATE,			K_PREMIUM,		PAY_RATE,		DELAY_RATE,		PAY_CHARGE,
		CD_PAYTYPE,		YN_TARGET)
SELECT	마감년월,		점포코드,		사원번호,		사원명,			보험사코드,
		증권번호,		회차,			장단구분,		계약구분,		수수료코드,
		영수일자,		0,				계약상태,       용도구분,		차량번호,
		보종코드,		보험료,			환산보험료,		0,				'',
		0,				조정환산,		지급율,			연체지급율,		지급액,
		정산지급타입,	정산대상여부  
  FROM  #자동차수수료

--자동차 환수--
INSERT  #결과_증번별
	   (ACCYYMM,		CD_BRANCH,		NO_EMP,			NM_KORNAME,		ISRCORPCD,
		CONTACTNO,		PAIDTIMES,		LONGSHORT_GB,	CONTRACT_GB,	ACCITEMCODE,
		DT_CONTRACT,	NEXT_TIMES,		CONTRACT_ST,	PAY_METHOD,		INSUR_AND_CAR,
		BOJONG_CODE,	MON_PREMIUM,	ADT_PREMIUM,	ISR_CHARGE,		DT_REORG,
		K_RATE,			K_PREMIUM,		PAY_RATE,		DELAY_RATE,		PAY_CHARGE,
		CD_PAYTYPE,		YN_TARGET)
SELECT	마감년월,		점포코드,		사원번호,		사원명,			보험사코드,
		증권번호,		회차,			장단구분,		계약구분,		수수료코드,
		영수일자,		0,				계약상태,       용도구분,		차량번호,
		보종코드,		보험료,			환수보험료,		0,				'',
		0,				조정환수,		지급율,			연체지급율,		지급액,
		정산지급타입,	정산대상여부  
  FROM  #자동차환수수수료

-- 환수수수료 --
INSERT #결과_증번별
		(ACCYYMM,		CD_BRANCH,		NO_EMP,			NM_KORNAME,		ISRCORPCD,	
		CONTACTNO,		PAIDTIMES,		LONGSHORT_GB,	CONTRACT_GB,	ACCITEMCODE,
		DT_CONTRACT,	NEXT_TIMES,		CONTRACT_ST,	PAY_METHOD,		INSUR_AND_CAR,
		BOJONG_CODE,	MON_PREMIUM,	ADT_PREMIUM,	ISR_CHARGE,		DT_REORG,
		K_RATE,			K_PREMIUM,		PAY_RATE,	    DELAY_RATE,		PAY_CHARGE,
		CD_PAYTYPE,		YN_TARGET)
SELECT  마감년월,		점포코드,		사원번호,		사원명,			보험사코드, 
		증권번호,		회차,			장단구분,		계약구분,		수수료코드,
		계약일자,		0,				'',				납입방법,		상품명,
		보종코드,		보험료,			환산보험료,		원수사환수액,	개편년월,
		0,				적용환산,		지급율,			연체지급율,		지급액,
		정산지급타입,	정산대상여부 
  FROM  #환수수수료
 WHERE  지급액 <> 0



-- 수수료 결과 (항목별) ----------------------------------------------------------------------------------------------------------------------------------------------

insert #결과_항목별
	  (ACCYYMM,			CD_BRANCH,			NO_EMP,				ACCITEMCODE,	ACCITEMNAME,
	   NM_KORNAME,		REC_COUNT,			CVT_AMOUNT,			K_PREMIUM,		CAL_AMOUNT,
	   ADD_AMOUNT,		PAY_AMOUNT,			TAX_YN,				DDT_YN,			CONTRACT_LIST,
	   USE_YN,			NO_REGIST,			DT_REGIST,			NO_MODIFY,		DT_MODIFY)
select ACCYYMM,			CD_BRANCH,			NO_EMP,				ACCITEMCODE,	'',
	   NM_KORNAME,		count(CONTACTNO),	sum(ADT_PREMIUM),	sum(K_PREMIUM),	sum(PAY_CHARGE),
	   0,				SUM(PAY_CHARGE),	'T',				'F',			'',
	   'T',				@등록사원코드,		GETDATE(),			@등록사원코드,	GETDATE()
  from #결과_증번별
 group by ACCYYMM, CD_BRANCH, NO_EMP, ACCITEMCODE, NM_KORNAME

INSERT #결과_항목별
	  (ACCYYMM,			CD_BRANCH,			NO_EMP,				ACCITEMCODE,	ACCITEMNAME,
	   NM_KORNAME,		REC_COUNT,			CVT_AMOUNT,			K_PREMIUM,		PAY_RATE,
	   CAL_AMOUNT,		ADD_AMOUNT,			PAY_AMOUNT,			TAX_YN,			DDT_YN,
	   CONTRACT_LIST,	USE_YN,				NO_REGIST,			DT_REGIST,		NO_MODIFY,		DT_MODIFY)
select 마감년월,		점포코드,			사원번호,			수수료코드,		수수료명,
	   사원명,			건수,				적용환산,			0,				0, 
	   지급액,			0,					지급액,				'T',			'F',
	   '',				'T',				@등록사원코드,		getdate(),		@등록사원코드,	getdate()
  from #표준FP수수료

INSERT #결과_항목별
	  (ACCYYMM,			CD_BRANCH,			NO_EMP,				ACCITEMCODE,	ACCITEMNAME,
	   NM_KORNAME,		REC_COUNT,			CVT_AMOUNT,			K_PREMIUM,		PAY_RATE,
	   CAL_AMOUNT,		ADD_AMOUNT,			PAY_AMOUNT,			TAX_YN,			DDT_YN,
	   CONTRACT_LIST,	USE_YN,				NO_REGIST,			DT_REGIST,		NO_MODIFY,		DT_MODIFY)
select 마감년월,		점포코드,			사원번호,			수수료코드,		수수료명,
	   사원명,			건수,				적용환산,			0,				0, 
	   지급액,			0,					지급액,				'T',			'T',
	   '',				'T',				@등록사원코드,		getdate(),		@등록사원코드,	getdate()
  from #표준FP환수수수료

INSERT #결과_항목별
	  (ACCYYMM,			CD_BRANCH,			NO_EMP,				ACCITEMCODE,	ACCITEMNAME,
	   NM_KORNAME,		REC_COUNT,			CVT_AMOUNT,			K_PREMIUM,		PAY_RATE,
	   CAL_AMOUNT,		ADD_AMOUNT,			PAY_AMOUNT,			TAX_YN,			DDT_YN,
	   CONTRACT_LIST,	USE_YN,				NO_REGIST,			DT_REGIST,		NO_MODIFY,		DT_MODIFY)
select 마감년월,		점포코드,			사원번호,			수수료코드,		수수료명,
	   사원명,			0,					0,					0,				0, 
	   CAL_AMOUNT,		0,					PAY_AMOUNT,			'T',			'F',
	   '',				'T',				@등록사원코드,		getdate(),		@등록사원코드,	getdate()
  from #신인정착지원수수료

INSERT #결과_항목별
	  (ACCYYMM,			CD_BRANCH,			NO_EMP,				ACCITEMCODE,	ACCITEMNAME,
	   NM_KORNAME,		REC_COUNT,			CVT_AMOUNT,			K_PREMIUM,		PAY_RATE,
	   CAL_AMOUNT,		ADD_AMOUNT,			PAY_AMOUNT,			TAX_YN,			DDT_YN,
	   CONTRACT_LIST,	USE_YN,				NO_REGIST,			DT_REGIST,		NO_MODIFY,		DT_MODIFY)
select 마감년월,		점포코드,			사원번호,			수수료코드,		수수료명,
	   사원명,			0,					0,					0,				0, 
	   CAL_AMOUNT,		0,					PAY_AMOUNT,			'T',			'F',
	   '',				'T',				@등록사원코드,		getdate(),		@등록사원코드,	getdate()
  from #도입양성수수료


/* 실테이블 반영 *********************************************************************/
delete from FAV5_PREMIUM_EACHDATA_RESULT where ACCYYMM = @업적년월

INSERT FAV5_PREMIUM_EACHDATA_RESULT
       (ACCYYMM,		CD_BRANCH,		NO_EMP,			ISRCORPCD,		CONTACTNO, 
	    PAIDTIMES,		LONGSHORT_GB,	CONTRACT_GB,	ACCITEMCODE,	NM_KORNAME, 
		DT_CONTRACT,	NEXT_TIMES,		CONTRACT_ST,	PAY_METHOD,		INSUR_AND_CAR,
		BOJONG_CODE,	MON_PREMIUM,	ADT_PREMIUM,	ISR_CHARGE,		DT_REORG, 
		K_RATE,			K_PREMIUM,		PAY_RATE,		DELAY_RATE,		PAY_CHARGE, 
		CD_PAYTYPE,		YN_TARGET)
SELECT  ACCYYMM,		CD_BRANCH,		NO_EMP,			ISRCORPCD,		CONTACTNO, 
	    PAIDTIMES,		LONGSHORT_GB,	CONTRACT_GB,	ACCITEMCODE,	NM_KORNAME, 
		DT_CONTRACT,	NEXT_TIMES,		CONTRACT_ST,	PAY_METHOD,		INSUR_AND_CAR,
		BOJONG_CODE,	MON_PREMIUM,	ADT_PREMIUM,	ISR_CHARGE,		DT_REORG, 
		K_RATE,			K_PREMIUM,		PAY_RATE,		DELAY_RATE,		PAY_CHARGE, 
		CD_PAYTYPE,		YN_TARGET 
  FROM #결과_증번별
 WHERE CD_BRANCH like @점포코드+'%'
----------------------------------------------------------------------------------------
delete from FAV5_PREMIUM_ACCITEM_RESULT where ACCYYMM = @업적년월

INSERT FAV5_PREMIUM_ACCITEM_RESULT
	  (ACCYYMM,		CD_BRANCH,		NO_EMP,			ACCITEMCODE,		ACCITEMNAME,
	   NM_KORNAME,	REC_COUNT,		CVT_AMOUNT,		K_PREMIUM,			PAY_RATE,
	   CAL_AMOUNT,	ADD_AMOUNT,		PAY_AMOUNT,		TAX_YN,DDT_YN,		CONTRACT_LIST,
	   USE_YN,		NO_REGIST,		DT_REGIST,		NO_MODIFY,			DT_MODIFY)
SELECT ACCYYMM,		CD_BRANCH,		NO_EMP,			ACCITEMCODE,		ACCITEMNAME,
	   NM_KORNAME,	REC_COUNT,		CVT_AMOUNT,		K_PREMIUM,			PAY_RATE,
	   CAL_AMOUNT,	ADD_AMOUNT,		PAY_AMOUNT,		TAX_YN,DDT_YN,		CONTRACT_LIST,
	   USE_YN,		NO_REGIST,		DT_REGIST,		NO_MODIFY,			DT_MODIFY 
 FROM #결과_항목별
/**************************************************************************************/

-- select * from FAV5_PREMIUM_EACHDATA_RESULT where ACCYYMM = '201602'
-- select accitemname,count(*) from FAV5_PREMIUM_ACCITEM_RESULT  where ACCYYMM = '201602' group by accitemname
 

 
