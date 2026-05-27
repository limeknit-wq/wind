-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.03
-- Description:	인사기본 등록/조회 - 마스터

-- exec P_SawonReg_인사기본조회_마스터 'AMEGA'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonReg_인사기본조회_마스터]
@사원코드		AS VARCHAR(10)

AS 

BEGIN

	SET NOCOUNT ON;

	select	A.*
	,		CASE	WHEN ISNULL(A.주민번호, '') = ''
					THEN
						0
					ELSE
						CASE	WHEN ISDATE('19' + LEFT(A.주민번호, 6)) = 1
								THEN
									DATEDIFF(YY, LEFT(CASE(SUBSTRING(A.주민번호, 7, 1))	WHEN '0'
																						THEN
																							'18' + A.주민번호 
																						WHEN '9'
																						THEN
																							'18' + A.주민번호 
																						WHEN '3'
																						THEN
																							'20' + A.주민번호 
																						WHEN '4'
																						THEN
																							'20' + A.주민번호
																						ELSE
																							'19' + A.주민번호
																						END, 8), CONVERT(VARCHAR(8), getdate(), 112))
								ELSE
									0
								END
					END AS 나이

	--,		B.협회지점번호
	,       B.전화번호 as 지점전화번호
	,		'' 사무실번호

	,		'' 팩스번호
	,		'' 지점우편번호
	,		'' 지점주소
	,		A.본부명+' > '+A.지점명 as 지점조직명
    ,       C.위촉차월수
	,		D.시작일자 AS 발령일자
	,		CASE WHEN EXISTS (select 1 from 사원_후보자_임직원 e where e.사원코드 = @사원코드) 
			THEN  (select Max(일련번호) from 사원_후보자_임직원 e where e.사원코드 = @사원코드  ) 
			ELSE  (select Max(일련번호) from 사원_후보자_영업사원 e where e.사원코드 = @사원코드  ) 
			END as 입사신청서_일련번호
--	,      case when isnull(a.사원아이디,0) = 0 then '/Emp/' else '/JEO_Emp/'+convert(varchar,a.사원아이디)+'/Picture/' end +a.사진 as 사진경로
--	,	   '/Emp/'+convert(varchar,a.사원아이디)+'/Picture/' end +a.사진 as 사진경로
	,		'/Emp/Emp/' + a.사진 as 사진경로
	,      left(A.주민번호,6)+' - *******' as 주민번호_본인 
	,      C2.사원명 as 수정사원명
	from	사원마스터V_상세 A(nolock)
			LEFT OUTER JOIN 점포마스터v B(nolock) ON A.지점 = B.점포코드
			left outer join 사원마스터v C(nolock) on C.사원코드 = A.사원코드
			--left outer join 사원_수수료계산요소 su1(nolock) on a.사원코드 = su1.사원코드 and su1.구분코드 = '04' -- SS지급액
			--left outer join 사원_수수료계산요소 su2(nolock) on a.사원코드 = su2.사원코드 and su2.구분코드 = '07' -- SS PLUS -> Y/N
			--left outer join 사원_수수료계산요소 su3(nolock) on a.사원코드 = su3.사원코드 and su3.구분코드 = '05' -- 멘토AA
			--left outer join 사원_수수료계산요소 su4(nolock) on a.사원코드 = su4.사원코드 and su4.구분코드 = '06' -- 정착지원 
			left outer join 사원마스터 C2(nolock) on a.수정사원코드 = C2.사원코드 
			INNER JOIN 직급변경이력V D ON D.사원코드 = A.사원코드 AND D.종료일자 = '99991231'
	where a.사원코드 = @사원코드


	/*
 04:ss지급액
 07:ssplus
 05 :멘토AA
 06 : 정착지급
 select * from 사원_수수료계산요소v
 where 구분코드 in ('04','07','05','06')
  and 사원코드 ='000495'
 order by 사원코드 
 */
	--SELECT A.협회지점번호, 전화번호, 팩스번호, 우편번호, 주소, A.* FROM 점포마스터 A INNER JOIN F_ORG_TopDown_현시점('0000000210') B ON A.점포코드 = B.점포코드

	/* select * ,CASE WHEN ISNULL(주민번호,'')='' THEN 0 ELSE datediff(yy,left(case(substring(주민번호,7,1)) when '0' then '18'+주민번호 
																when '9' then '18'+주민번호 
																when '3' then '20'+주민번호 
																when '4' then '20'+주민번호 else '19'+주민번호 end,8),convert(char(8),getdate(),112)) END as 나이,
  본부명+' > '+지사명+' > '+지점명 as 지점조직명
 from 사원마스터V a(nolock)
where a.사원코드 = #사원코드#*/
END

