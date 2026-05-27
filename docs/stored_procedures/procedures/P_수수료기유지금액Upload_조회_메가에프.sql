

-- 구 vfc -> 신 vfc 이관 2021.03.15 완료
/******************************************************************************
-- Author:		임준용
-- Create date: 2020.01.022
-- Description:	 기유지수수료 지급액 엑셀 업로드
-- EXEC P_수수료기유지금액Upload_조회_메가에프 '202107'
-- 참고사항
******************************************************************************/
CREATE PROCEDURE [dbo].[P_수수료기유지금액Upload_조회_메가에프](
    @마감년월   VARCHAR(8) = ''
)	
AS
BEGIN
    SET NOCOUNT ON;

    set @마감년월 = left(@마감년월,6)

    select   a.마감년월,a.본부코드,a.수금사원코드,수금사원.사원명 as 수금사원명
            ,a.보험사코드,b.NM_CODE AS 보험사명,a.증권번호,a.계약일자,a.계약자명,a.상품종류
            ,a.상품명,a.계약상태
			,a.보험료,a.환산보험료,a.지급회차, a.수수료명,a.지급수수료
            ,a.장기관리자코드1,a.장기관리자수수료1,관리1.사원명 as 장기관리자명1
            ,a.장기관리자코드2,a.장기관리자수수료2,관리2.사원명 as 장기관리자명2
            ,a.장기관리자코드3,a.장기관리자수수료3,관리3.사원명 as 장기관리자명3
            ,a.장기관리자코드4,a.장기관리자수수료4,관리4.사원명 as 장기관리자명4
            ,a.장기관리자코드5,a.장기관리자수수료5,관리5.사원명 as 장기관리자명5
            ,a.일반관리자코드1,a.일반관리자수수료1,관리6.사원명 as 일반관리자명1
            ,a.자동차관리자코드1,a.자동차관리자수수료1,관리7.사원명 as 자동차관리자명1
			,a.자동차추가관리자코드1,a.자동차추가관리자수수료1,관리9.사원명 as 자동차추가관리자명1
			,a.자동차추가관리자코드2,a.자동차추가관리자수수료2,관리10.사원명 as 자동차추가관리자명2
            ,a.유치자코드1,a.유치자수수료1,유치자.사원명 as 유치자명
    from    수수료기유지지급액업로드_메가에프 as a (nolock)
    left outer join
            SY_HRCODE as b (nolock)
    on      B.CL_CODE = 'IS01' AND a.보험사코드 = b.CD_CODE
    left outer join
            사원마스터 as 수금사원 (nolock)
    on      a.수금사원코드 = 수금사원.사원코드
    left outer join
            사원마스터 as 관리1 (nolock)
    on      a.장기관리자코드1 = 관리1.사원코드
    left outer join
            사원마스터 as 관리2 (nolock)
    on      a.장기관리자코드2 = 관리2.사원코드
    left outer join
            사원마스터 as 관리3 (nolock)
    on      a.장기관리자코드3 = 관리3.사원코드
    left outer join
            사원마스터 as 관리4 (nolock)
    on      a.장기관리자코드4 = 관리4.사원코드
    left outer join
            사원마스터 as 관리5 (nolock)
    on      a.장기관리자코드5 = 관리5.사원코드
    left outer join
            사원마스터 as 관리6 (nolock)
    on      a.일반관리자코드1 = 관리6.사원코드
    left outer join
            사원마스터 as 관리7 (nolock)
    on      a.자동차관리자코드1 = 관리7.사원코드
	left outer join
            사원마스터 as 관리9 (nolock)
    on      a.자동차추가관리자코드1 = 관리9.사원코드
	left outer join
            사원마스터 as 관리10 (nolock)
    on      a.자동차추가관리자코드2 = 관리10.사원코드
    left outer join
            사원마스터 as 유치자 (nolock)
    on      a.유치자코드1 = 유치자.사원코드
    where   a.마감년월 = @마감년월
	order by a.마감년월,a.본부코드,a.보험사코드,a.증권번호,a.수금사원코드
END
