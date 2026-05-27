
-- =============================================
-- Author: 임준용
-- Create date: 2016-02-22
-- Description: 지점신청관리 조회

/* 수정
구 -> 신전산 프로그램 컨버트 작업
*/

-- P_조직_지점개설신청_조회_지점정보 '0000000080','0000002811','0000003197'
-- =============================================
CREATE PROCEDURE [dbo].[P_조직_지점개설신청_조회_지점정보]
(
    @본부코드     varchar(10) = ''
    ,@지사코드     varchar(10) = ''
    ,@지점코드     varchar(80) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    /*
      1.점포분류  : 필드명 - [ 실제호칭명 ]
      01 : 사업단  [사업단]
      02 : 본부    [본부]
      04 : 지점    [지점]
      05 : 센터    [센터]
      06 : 팀      [팀]
    */

    -- 기초자료
    select  distinct 
            사업단 as 본부, 사업단명 as 본부명
            ,본부 as 지사,본부명 as 지사명
            ,지점,지점명
    into    #tmp_지점
    from    점포마스터v (nolock)
    /*
    where   본부 = @본부코드
    and     지사 = @지사코드
    and     지점 = @지점코드
    */
    where   사업단 = @본부코드
    and     본부 = @지사코드
    and     지점 = @지점코드

    -- 결과
    select  a.본부 as 본부코드
            ,a.본부명
            ,a.지사 as 지사코드
            ,a.지사명
            ,a.지점 as 지점코드
            ,a.지점명
            ,isnull(b.협회등록지점장코드,'') as 지점장코드
            ,isnull(c.사원명,'') as 지점장명
            ,c.주민번호
            ,isnull(c.휴대폰1,'')+isnull(c.휴대폰2,'')+isnull(c.휴대폰3,'') as 지점장휴대전화
            ,b.전화번호
            ,b.소재지지역코드 as 지역
            ,b.평수
            ,b.팩스번호 as FAX
            ,b.우편번호 
            ,b.주소
            ,'' as 상세주소
            ,b.협회지점번호 as 협회등록코드
            ,b.협회신고일 as 협회등록일
    from    #tmp_지점 as a
    inner join
            점포마스터 as b (nolock)
    on      a.지점 = b.점포코드
    left outer join
            사원마스터 as c (nolock)
    on      b.협회등록지점장코드 = c.사원코드
END
