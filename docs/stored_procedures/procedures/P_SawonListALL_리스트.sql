
CREATE PROC [dbo].[P_SawonListALL_리스트]
/*========================================================*/
-- 작성일	:	2017.06.16
-- 작성자	:	IC,Kim
-- 설명		:	사원 전체 리스트
-- 변경이력	:	2016.09.22 지사용 추가 : 계좌정보 제거

-- EXEC P_SawonListALL_리스트 'ALL','0000000001','','','','','위촉일자','20170101','20172131',''
-- select * from 사원마스터 where 점포코드 = '0000000286'
--select * from [dbo].[F_ORG_TopDown_현시점]('0000000987')
-- ,N'ALL',N'0000000001',NULL,NULL,NULL,NULL,N'위촉일자',N'20000101',N'20171010',N'위촉'
--SELECT * FROM 사원_보수교육관리_업로드
--   exec P_SawonListALL_리스트 '0000000000','김경록',NULL,NULL, '입사일자','20000101','20200131','','F'  

-- EXEC P_SawonListALL_리스트 '0000000000','','','','입사일자','19700101','20240213','','A',''
/*========================================================*/ 
     @점포코드	AS NVARCHAR(10)
    ,@사원명	AS NVARCHAR(30)
    ,@사원코드	AS VARCHAR(10)
    ,@직책코드	AS NVARCHAR(10) 
    ,@조회일자구분	AS NVARCHAR(20) -- 위촉일자, 해촉일자
    ,@시작일자	AS VARCHAR(8) = ''
    ,@종료일자	AS VARCHAR(8) = ''
    ,@재직구분	AS VARCHAR(20) = ''	 
    ,@폐쇄여부  as varchar(10) = ''    -- T: 유지만 -- F:폐쇄만 -- A :전체
    ,@고유번호  as varchar(20) = ''    -- T: 
AS
BEGIN
    SET NOCOUNT ON;
    
	DECLARE @YYYY1      AS  NVARCHAR(4)
    ,       @YYYY2      AS  NVARCHAR(4)
	,       @사용여부   varchar(1)

--	if (isnull(@폐쇄여부,'') = 'T' )
--	    set @사용여부 = ''
--	else
--	    set @사용여부 = 'T'

    set @사원코드 = isnull(@사원코드,'')
    set @사원명 = isnull(@사원명,'')
    set @재직구분 = isnull(@재직구분,'')
    set @직책코드 = isnull(@직책코드,'')
    set @고유번호 = isnull(@고유번호,'')

    if (@조회일자구분 = '입사일자')
    begin
	    select  a.사원코드, a.사원명, 입사일자, 퇴직일자  --, a.협회등록여부 
                , case a.생보협회경력여부 when '01' THEN '신인' when '02' THEN '경력' END AS 생보협회경력여부
                , case a.손보협회경력여부 when '01' THEN '신인' when '02' THEN '경력' END AS 손보협회경력여부
                 --		, a.손보협회경력여부
                , a.생보협회등록일자,a.생보협회말소일자
                , a.손보협회등록일자,a.손보협회말소일자
                , s2.NM_CODE as 생보협회보험사
                , s3.NM_CODE as 손보협회보험사
                , d2.NM_CODE as 생보자격명
                , d3.NM_CODE as 손보자격명
                , isnull(a.협회고유번호,'') as 협회고유번호
                ,a.계좌번호
                ,a.예금주
                ,a.은행
                ,bcd.NM_CODE AS 은행명
                ,a.직책 as 직책명
                ,재직구분명 AS 재직구분
                --,사원구분
                , case a.사원구분 when '001' THEN '영업사원' when '002' THEN '임직원' END AS 사원구분
                , left(isnull(주민번호,''),6) 생년월일 
                , a.휴대폰 , a.이메일, 현주소우편번호, isnull(현주소1,'') + ', ' + isnull(현주소2,'') as 자택상세주소
                , a.사업단, a.본부, a.지점, a.센터, a.팀 
                , a.사업단명, a.본부명, a.지점명, a.센터명, a.팀명 
                , case when a.변액자격='Y' then '유' else '무' end 변액유무, a.변액일자, a.변액번호 , d.NM_CODE as 변액자격증 -- a.변액자격증종류
                , f.이수기간 as 보수교육일자,a.생보교육시작일자,a.생보교육종료일자, a.손보교육시작일자,a.손보교육종료일자 
                , e.협회등록유무
                , a.협회지점번호 
                , a.협회신고명
            		    + case when e.사용여부='F' then '(폐쇄)' else '' end as 협회신고명 
                , a.주민번호
                , ISNULL(a.생보자격구분, '') AS 생보협회자격 -- 2023-09-07 추가
                , ISNULL(a.손보자격구분, '') AS 손보협회자격 -- 2023-09-07 추가
                , case when (a.생보협회등록일자 is null or a.생보협회등록일자 ='') then a.손보협회등록일자
            				    when (a.손보협회등록일자 is null or a.손보협회등록일자 ='') then a.생보협회등록일자
            				    when a.생보협회등록일자 > a.손보협회등록일자 then a.손보협회등록일자
            				    when a.생보협회등록일자 < a.손보협회등록일자 then a.생보협회등록일자 
            				    when a.생보협회등록일자 = a.손보협회등록일자 then a.생보협회등록일자 
            		    end as 위촉일,
            		    case when (a.생보협회등록일자 is null or a.생보협회등록일자 ='') then '1'
            				    when (a.손보협회등록일자 is null or a.손보협회등록일자 ='') then '0'
            				    when a.생보협회등록일자 > a.손보협회등록일자 then '1'
            				    when a.생보협회등록일자 < a.손보협회등록일자 then '0'
            				    when a.생보협회등록일자 = a.손보협회등록일자 then '0'
            		    end as 위촉일구분 
                ,a.비고
                ,a.영업게시일
                ,a.도입자사원명 AS 유치사원명
                ,a.도입자사원코드 AS 유치사원코드
                ,a.조직권한명
                -- 2026.01.15 유정목 : 배은숙 파트장 요청
                ,a.사원명_영문
        from    사원마스터V_상세 a (nolock)
        INNER JOIN F_ORG_TopDown(@점포코드) DT ON A.직상점포코드 = DT.점포코드 AND DT.사용여부=	CASE @폐쇄여부 WHEN 'A' THEN DT.사용여부
																									    ELSE @폐쇄여부 END			
	    --	  INNER JOIN 사원마스터V a2 ON a.사원코드 = a2.사원코드
		    left outer join 점포마스터v e(nolock) on a.지점 = e.점포코드
		    left outer join SY_HRCODE d(nolock) on a.변액자격증종류 = d.CD_CODE and d.CL_CODE='HU218' 
		    left outer join SY_HRCODE d2(nolock) on a.생보자격구분 = d2.CD_CODE and d2.CL_CODE='HU203' 
		    left outer join SY_HRCODE d3(nolock) on a.손보자격구분 = d3.CD_CODE and d3.CL_CODE='HU203' 
		    left outer join SY_HRCODE s2(nolock) on a.생보협회보험사 = s2.CD_CODE and s2.CL_CODE='IS01' 
		    left outer join SY_HRCODE s3(nolock) on a.손보협회보험사 = s3.CD_CODE and s3.CL_CODE='IS01'
		    left outer join SY_HRCODE bcd (nolock) on a.은행 = bcd.CD_CODE and bcd.CL_CODE='SY24'
		    
            -- left outer join 사원_보수교육관리 f(nolock) on a.사원코드 = f.사원코드 and f.이수종료일= (SELECT MAX(이수종료일) FROM 사원_보수교육관리 (nolock) where 사원코드 = a.사원코드)
            left outer join ( -- 2024-12-10 로직수정, 성능이슈추가처리
                select  s1.사원코드,s1.이수기간
                from    사원_보수교육관리 as s1 (nolock)
                inner join (
                    select  사원코드,max(이수종료일) as 이수종료일
                    from    사원_보수교육관리 as s1 (nolock)
                    where   isnull(이수종료일,'') <> ''
                    group by 사원코드
                ) as s2
                on  s1.사원코드 = s2.사원코드
                and isnull(s1.이수종료일,'') = s2.이수종료일
            ) as f
            on a.사원코드 = f.사원코드 

	    where a.사원코드 like  @사원코드+'%'  
	    and a.사원명 like  @사원명+'%'      
	    and a.입사일자 between   @시작일자 and @종료일자
	    and a.재직구분 like @재직구분+'%' 
	    and a.직책코드 like @직책코드+'%' 

        -- 성능처리를 위해수정, 2023-11-06
        -- and isnull(a.협회고유번호,'') like isnull(@고유번호,'')+'%'
        -- and (case when @고유번호 = '' then '' else isnull(a.협회고유번호,'') end) like (case when @고유번호 = '' then '' else @고유번호+'%' end)
        order by DT.순서3
    end 
    else  begin
		select a.사원코드, a.사원명, 입사일자, 퇴직일자  --, a.협회등록여부 
		--, a.생보협회경력여부, a.손보협회경력여부
		
		, case a.생보협회경력여부 when '01' THEN '신인' when '02' THEN '경력' END AS 생보협회경력여부
		, case a.손보협회경력여부 when '01' THEN '신인' when '02' THEN '경력' END AS 손보협회경력여부
		, a.생보협회등록일자,a.생보협회말소일자
		, a.손보협회등록일자,a.손보협회말소일자
		, s2.NM_CODE as 생보협회보험사
		, s3.NM_CODE as 손보협회보험사
		, d2.NM_CODE as 생보자격명
		, d3.NM_CODE as 손보자격명
		, '' 협회등록여부, a.협회고유번호 
		
		,a.은행
		,bcd.NM_CODE AS 은행명
		,a.직책 as 직책명
		--, 재직구분
		
		,재직구분명 AS 재직구분
		--,사원구분
		, case a.사원구분 when '001' THEN '영업사원' when '002' THEN '임직원' END AS 사원구분
		,  left(isnull(주민번호,''),6) 생년월일 
		, a.휴대폰 , a.이메일, 현주소우편번호, isnull(현주소1,'') + ', ' + isnull(현주소2,'') as 자택상세주소
        , a.사업단, a.본부, a.지점, a.센터, a.팀 
		, a.사업단명, a.본부명, a.지점명, a.센터명, a.팀명 
		, case when a.변액자격='Y' then '유' else '무' end 변액유무, a.변액일자, a.변액번호 , d.NM_CODE as 변액자격증 -- a.변액자격증종류
		, isnull(a.생보교육시작일자, a.손보교육시작일자) as 보수교육일자,a.생보교육종료일자, a.손보교육시작일자,a.손보교육종료일자 
		, e.협회지점번호, e.협회신고명 + case when e.사용여부='F' then '(폐쇄)' else '' end as 협회신고명, a.주민번호 
		, ISNULL(a.생보자격구분, '') AS 생보협회자격 -- 2023-09-07 추가
		, ISNULL(a.손보자격구분, '') AS 손보협회자격 -- 2023-09-07 추가
		, case when (a.생보협회등록일자 is null or a.생보협회등록일자 ='') then a.손보협회등록일자
					 when (a.손보협회등록일자 is null or a.손보협회등록일자 ='') then a.생보협회등록일자
					 when a.생보협회등록일자 > a.손보협회등록일자 then a.손보협회등록일자
					 when a.생보협회등록일자 < a.손보협회등록일자 then a.생보협회등록일자 
					 when a.생보협회등록일자 = a.손보협회등록일자 then a.생보협회등록일자 
				end as 위촉일,
				case when (a.생보협회등록일자 is null or a.생보협회등록일자 ='') then '1'
					 when (a.손보협회등록일자 is null or a.손보협회등록일자 ='') then '0'
					 when a.생보협회등록일자 > a.손보협회등록일자 then '1'
					 when a.생보협회등록일자 < a.손보협회등록일자 then '0'
					 when a.생보협회등록일자 = a.손보협회등록일자 then '0'
				end as 위촉일구분 
		,a.비고
		, a.영업게시일
		,a.도입자사원명 AS 유치사원명
		,a.도입자사원코드 AS 유치사원코드
		,a.조직권한명
        -- 2026.01.15 유정목 : 배은숙 파트장 요청
        ,a.사원명_영문
		  from 사원마스터V_상세 a (nolock)
			  INNER JOIN F_ORG_TopDown(@점포코드) DT ON A.직상점포코드 = DT.점포코드 AND DT.사용여부=	CASE @폐쇄여부 WHEN 'A' THEN DT.사용여부
																										ELSE @폐쇄여부 END			
			  left outer join 점포마스터v e(nolock) on a.지점 = e.점포코드
			  left outer join SY_HRCODE d(nolock) on a.변액자격증종류 = d.CD_CODE and d.CL_CODE='HU218' 
			  left outer join SY_HRCODE d2(nolock) on a.생보자격구분 = d2.CD_CODE and d2.CL_CODE='HU203' 
			  left outer join SY_HRCODE d3(nolock) on a.손보자격구분 = d3.CD_CODE and d3.CL_CODE='HU203' 
			  left outer join SY_HRCODE s2(nolock) on a.생보협회보험사 = s2.CD_CODE and s2.CL_CODE='IS01' 
			  left outer join SY_HRCODE s3(nolock) on a.손보협회보험사 = s3.CD_CODE and s3.CL_CODE='IS01' 
			  left outer join SY_HRCODE bcd (nolock) on a.은행 = bcd.CD_CODE and bcd.CL_CODE='SY24'
		 where a.사원코드 like  @사원코드+'%'  
		   and a.사원명 like  @사원명+'%'      
		   and 퇴직일자 between  @시작일자 and @종료일자
		   and 재직구분 like @재직구분+'%'  
		   and 직책코드 like @직책코드+'%' 
		   
           -- 성능처리를 위해수정, 2023-11-06
           -- and isnull(a.협회고유번호,'') like isnull(@고유번호,'')+'%' 
           -- and (case when @고유번호 = '' then '' else isnull(a.협회고유번호,'') end) like (case when @고유번호 = '' then '' else @고유번호 end)+'%'
       order by DT.순서3 
    end

 END  
    