-- =============================================
-- Author:		오종민
-- Create date: 2016.03.16
-- Description:	계약 수금 반영

/*
select * from 계약_수금마스터 where 업적년월 = '201604' and 계약반영여부 = 'Y' order by 증권번호

select	a.계약반영여부, a.계약미반영사유, b.*
from	계약_수금마스터 a
		inner join 계약마스터v b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
where	업적년월 = '201604'
order by a.증권번호
*/
-- exec P_ContractUpload_수금_보유계약반영 '201707','ISR105','ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금_보유계약반영_bak](
	@업적년월		varchar(8)	= ''
	, @보험사코드	varchar(15) = ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
		
	SELECT	MAX(a.보험사코드)															AS 보험사코드
	,		a.증권번호																	AS 증권번호
	,		a.증권번호																	AS 구증권번호
	,		MAX(a.계약일자)																AS 계약일자
	,		MAX(a.상품명)																AS 상품명
	,		CASE	WHEN MAX(a.납입방법) = '' 
					THEN
						'월납'
					ELSE
						CASE	MAX(a.납입방법)
								WHEN '1'	THEN '월납'
								WHEN '3'	THEN '3월납'
								WHEN '6'	THEN '6월납'
								WHEN '년납'	THEN '연납'
								ELSE
									MAX(a.납입방법)
								END
					END																	AS 납입방법
	,		MAX(a.보험료)																AS 원보험료
	,		MAX(a.보험료)																AS 실보험료
	,		CASE	WHEN MAX(a.납입방법) = '월납'
					THEN
						MAX(a.보험료)
					ELSE
						0
					END																	AS 월납P
				
	,		CASE	WHEN MAX(a.납입방법)     = '' 
					THEN
						MAX(a.보험료)
					ELSE
						CASE	MAX(a.납입방법)
								WHEN '1'		THEN CONVERT(INT, MAX(a.보험료))
								WHEN '월납'		THEN CONVERT(INT, MAX(a.보험료))
								WHEN '3'		THEN CONVERT(INT, MAX(a.보험료) / 3)
								WHEN '3월납'	THEN CONVERT(INT, MAX(a.보험료) / 3)
								WHEN '6'		THEN CONVERT(INT, MAX(a.보험료) / 6)
								WHEN '6월납'	THEN CONVERT(INT, MAX(a.보험료) / 6)
								WHEN '년납'		THEN CONVERT(INT, MAX(a.보험료) / 12)
								WHEN '연납'		THEN CONVERT(INT, MAX(a.보험료) / 12)
								ELSE
									CONVERT(INT, MAX(a.보험료))
								END
					END																	AS 월납환산P

	,		MAX(a.수금인사용인)															AS 관리사용인코드
	,		MAX(a.수금인사번)															AS 관리사원코드
	,		MAX(a.수금인사용인)															AS 수금사용인코드
	,		MAX(a.수금인사번)															AS 수금사원코드
	,		MAX(a.수금인사용인)															AS 모집사용인코드
	,		MAX(a.수금인사번)															AS 모집사원코드
	,		MAX(a.계약자명)																AS 계약자명
	,		'S'																			AS 접수상태
	,		@등록사원코드																AS 등록사원코드
	,		GETDATE()																	AS 등록일자
	,		@등록사원코드																AS 수정사원코드
	,		GETDATE()																	AS 수정일자
	INTO	#계약_수금반영
	FROM	계약_수금업로드 as a (nolock)
			
			left outer join 계약마스터 as G (nolock)
			on a.보험사코드 = G.보험사코드
			and a.증권번호 = G.증권번호

			left outer join 사원_사용인코드 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and a.수금인사용인 = b.사용인코드
			and isnull(b.위촉일자,'') <> ''

	WHERE	a.업적년월 = @업적년월
	AND		a.보험사코드 = @보험사코드
	AND		G.증권번호 IS NULL				
	AND		b.사용인코드 IS NOT NULL
	group by a.증권번호

	-- 수금인 정리
	update	a
	set		수금사원코드 = e.사원코드
	,		관리사원코드 = f.사원코드
	,		모집사원코드 = g.사원코드
	from	#계약_수금반영 as a
			-- 수금인
			left outer join 사원_사용인코드 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and a.수금사용인코드 = b.사용인코드

			left outer join 사원마스터 as e (nolock)
			on b.사원코드 = e.사원코드

			-- 관리인
			left outer join 사원_사용인코드 as c (nolock)
			on a.보험사코드 = c.보험사코드
			and a.관리사용인코드 = c.사용인코드

			left outer join 사원마스터 as f (nolock)
			on c.사원코드 = f.사원코드

			-- 모집인
			left outer join 사원_사용인코드 as d (nolock)
			on a.보험사코드 = d.보험사코드
			and a.모집사용인코드 = d.사용인코드

			left outer join 사원마스터 as g (nolock)
			on d.사원코드 = g.사원코드

		
	-- 최종반영
	INSERT INTO 계약마스터(보험사코드, 증권번호, 구증권번호, 계약일자, 상품명, 납입주기, 원보험료, 실보험료, 월납P, 월납환산P
			, 관리인사용인코드, 관리사원코드, 수금사용인코드, 수금사원코드, 모집사용인코드, 모집사원코드
			, 계약자명, 접수상태, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	보험사코드, 증권번호, 구증권번호, 계약일자, 상품명, 납입방법, 원보험료, 실보험료, 월납P, 월납환산P
			, 관리사용인코드, 관리사원코드, 수금사용인코드, 수금사원코드, 모집사용인코드, 모집사원코드
			, 계약자명, 접수상태, 등록사원코드, 등록일자, 수정사원코드, 수정일자
	FROM	#계약_수금반영
END