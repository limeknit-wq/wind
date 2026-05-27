


CREATE PROC [dbo].[P_BranchAddressQ_조회]
/*========================================================*/
-- 작성일	:	2016.06.08
-- 작성자	:	
-- 설명		:	점포현황 조회
-- 변경이력	:	
-- EXEC [P_BranchAddressQ_조회] '0000000001', ''
/*========================================================*/
 @점포코드			AS	NVARCHAR(10)
-- @CD_REGION		AS	NVARCHAR(10)
--,@CD_DIVISION		AS	NVARCHAR(10)
--,@CD_DEPT			AS	NVARCHAR(10)
,@직할여부			AS	NVARCHAR(10)	-- @GUBUN 본점만 OR 지점만 OR 전체
AS
  
BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @지점코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드

		IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
				SET @지점코드 = @점포코드
			END

	SELECT																				--A.CD_COMPANY,
			A.점포코드													AS CD_DEPT

	--,		CASE WHEN B.NM_CODE	= '본부'
	--		THEN '본사' ELSE B.NM_CODE END								AS NM_REGION
	,       replace(A.본부명,'본부', '')                                                      as NM_REGION		
	,		CASE WHEN D.점포명	= '회사전체' OR D.점포명 IS NULL
			THEN '본사' ELSE D.점포명 END								AS NM_DIVISION
			
	,		A.점포명													AS NM_BRANCH
	
	,		F.J_MEMBER
	,		''															AS NM_CHIEF		--대표자항목 추가시 정정
	,		A.휴대폰													AS NO_HP
	,		A.전화번호													AS NO_TEL
	,		A.팩스번호													AS NO_FAX
	
	,		A.우편번호													AS NO_POST
	,		A.주소														AS NM_ADDR

	,		A.설립승인일												AS DT_BIRTH
	,		A.협회신고일												AS OPENDT
	,		A.협회폐쇄일												AS CLOSEDT
	
	,		CASE WHEN A.점포코드 IN ('0000000010', '0000000271')			--'AAKG','AAKH'
			THEN	''
			ELSE	CASE WHEN ISNULL(A.본지사계약, 'F') = 'T'
					THEN 'O' ELSE 'X' END
			END																			AS YN_CONTRACT
	,		A.협회지점번호																AS NO_SOCIETY
	,		A.협회신고명
	,		A.협회등록지점장코드
	,		A.협회등록지점장명															AS SOCENT_CHIEF

	,		A.사용인감번호																AS NO_USESEAL

	,		A.점포영업유무																AS YN_LEASEDISPLAY
	,		CASE WHEN ISNULL(A.소득정산대상유무, 'F') = 'T' THEN 'O' ELSE 'X' END		AS YN_INCOME
	,		CASE WHEN ISNULL(G.YN_LEASE, 'F') = 'T' THEN 'O' ELSE 'X' END				AS YN_LEASE
	,		ISNULL(I.NM_CODE, '')														AS STS_LEASE
	,		CASE WHEN ISNULL(G.YN_LEASE, 'F') = 'T'
			THEN ISNULL(H.NM_CODE, '')
			ELSE ''
			END																			AS LEASE_ISRNAME
	
	,		CASE WHEN ISNULL(A.수수료대상유무, 'F') = 'T' THEN 'O' ELSE '' END			AS ACCAUTHORITY

	,       CASE WHEN ISNULL( J.DOC_DT_OPEN	, '' ) != '' THEN J.DOC_DT_OPEN
			ELSE ''
			END																			AS DOC_DT_OPEN
	,       CASE WHEN ISNULL( J.DOC_NO		, '' ) != '' THEN J.DOC_NO + ' 차'
			ELSE ''
			END																			AS DOC_NO
	,		A.본지사계약제출지점장  
	,		A.대표자명
	FROM	점포마스터v					A				--IS_ACCCOMPANY
			LEFT JOIN SY_HRCODE			B	ON	B.CL_CODE = 'IS20' AND A.지역코드 = B.CD_CODE
			--LEFT JOIN 점포마스터		C	ON	A.점포코드 = C.점포코드
			LEFT JOIN 점포마스터		D	ON	A.직상점포코드 = D.점포코드
			LEFT JOIN 점포마스터		E	ON	D.직상점포코드 = E.점포코드
			
			LEFT OUTER JOIN	(
							--원수사 등록 FP코드로 재적인 검색
							SELECT	CASE WHEN J1.CD_DEPT in ('0000000001', 
															  '0000000002', 
															  '0000000003', 
															  '0000000004', 
															  '0000000005', 
															  '0000000006', 
															  '0000000007', 
															  '0000000008', 
															  '0000000009', 
															  '0000000010',
															  '0000000215',
															  '0000000216',
															  '0000000217',
															  '0000000218',
															  '0000000262',
															  '0000000263',
															  '0000000264',
															  '0000000265',
															  '0000000266',
															  '0000000267',
															  '0000000268',
															  '0000000269',
															  '0000000270',
															  '0000000271',
															  '0000000272',
															  '0000000273',
															  '0000000274',
															  '0000000275',
															  '0000000276',
															  '0000000277',
															  '0000000278',
															  '0000000279',
															  '0000000280',
															  '0000000281') THEN '0000000010' ELSE J1.CD_DEPT END	AS CD_DEPT			--A000101
							,		COUNT(DISTINCT(J1.NO_EMP))	AS J_MEMBER
							FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](CONVERT(NVARCHAR(8), GETDATE(), 112))	J1
							GROUP BY CASE WHEN J1.CD_DEPT in ('0000000001', 
															  '0000000002', 
															  '0000000003', 
															  '0000000004', 
															  '0000000005', 
															  '0000000006', 
															  '0000000007', 
															  '0000000008', 
															  '0000000009', 
															  '0000000010',
															  '0000000215',
															  '0000000216',
															  '0000000217',
															  '0000000218',
															  '0000000262',
															  '0000000263',
															  '0000000264',
															  '0000000265',
															  '0000000266',
															  '0000000267',
															  '0000000268',
															  '0000000269',
															  '0000000270',
															  '0000000271',
															  '0000000272',
															  '0000000273',
															  '0000000274',
															  '0000000275',
															  '0000000276',
															  '0000000277',
															  '0000000278',
															  '0000000279',
															  '0000000280',
															  '0000000281') THEN '0000000010' ELSE J1.CD_DEPT END
							
							UNION ALL
							
							--회사전체 재적인
							SELECT	'0000000001'					AS CD_DEPT			--A000001
							,		COUNT(DISTINCT(J1.NO_EMP))		AS J_MEMBER
							FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](CONVERT(NVARCHAR(8), GETDATE(), 112))	J1
							)			F	ON	A.점포코드 = F.CD_DEPT
			LEFT OUTER JOIN	(--임차정보
							SELECT	점포코드			AS CD_DEPT
							,		MAX(보험사코드)		AS ISRCORPCD
							,		'T'					AS YN_LEASE
							,		MAX(임차상태)		AS STS_LEASE
							FROM	점포_임차정보
							WHERE	임차상태 = 'A'
							GROUP BY 점포코드
							)			G	ON	A.점포코드 = G.CD_DEPT
			LEFT OUTER JOIN SY_HRCODE	H	ON	H.CL_CODE = 'IS01' AND G.ISRCORPCD = H.CD_CODE
			LEFT OUTER JOIN SY_HRCODE	I	ON	I.CL_CODE = 'IS126' AND G.STS_LEASE = I.CD_CODE
				
			LEFT OUTER JOIN (
								SELECT  점포코드		AS CD_DEPT
								,       MAX( 시작일자 )	AS DOC_DT_OPEN
								,       MAX( 문서번호 )	AS DOC_NO
								FROM    점포_계약서이력				--IS_OFFICE_CONTRACT_DOC
								WHERE   1=1
								AND     사용여부		= 'T'
								AND		종료일자		= '99991231'
								GROUP BY 점포코드
							)			J	ON	J.CD_DEPT  = A.점포코드
	WHERE	1 = 1
	--AND		A.YN_USE = 'T'
	AND		A.점포영업유무 = 'T'
	AND		A.점포코드 NOT IN ('0000000271', '0000000920', '0000000916', '0000000915', '0000000896', '0000000897') --'','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE'

	AND		(len(@직할여부)=0 OR A.직할여부 = @직할여부)

	AND		(len(@본부코드)=0 OR E.점포코드 = @본부코드)

	AND		(len(@지사코드)=0 OR D.점포코드 = @지사코드)

	AND		(len(@지점코드)=0 OR A.점포코드 = @지점코드)

	/*
	AND		( CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE E.CD_DEPT END)
		=	( CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE @CD_REGION END)

	AND		( CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE D.CD_DEPT END)
		=	( CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE @CD_DIVISION END)

	AND		( CASE WHEN @CD_DEPT = '' OR @CD_DEPT = '%' THEN '1' ELSE C.CD_DEPT END)
		=	( CASE WHEN @CD_DEPT = '' OR @CD_DEPT = '%' THEN '1' ELSE @CD_DEPT END) 
	*/

	ORDER BY A.순서3 --B.NO_SORT, 
	;

END


