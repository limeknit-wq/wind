

/*
  -- 보험상품비교설명확인서_목록_조회
  -- M : 마스터 조회
  -- T : 상세 조회
  -- 임준용  2017.09.12

  -- exec P_보험상품비교설명확인서_조회 'M','20170101','99991231','','','','','','','0000000001',''
  -- exec P_보험상품비교설명확인서_조회 'O','','','','','','201703','1'
  -- exec P_보험상품비교설명확인서_조회 'PD','','','','','','','201703','1'
  
  -- select * from 보험상품비교설명확인서_목록
  
  
*/
 CREATE proc [dbo].[P_보험상품비교설명확인서_조회]	
  @처리구분           varchar(5)='',	-- M:마스터, T:상세
  @신청_시작일자      varchar(8)='',	
  @신청_종료일자      varchar(8)='',	
  --@신청년월일련번호   int,			-- 신청년월의 Max+1  :  201704-1 , 201704-124  이렇게...
  @설계사원코드       varchar(10)='',	
  @보험사코드         varchar(10)='',	
  @계약자             varchar(50)='',	
  @보험상품           varchar(100)='',	
  @신청년월           varchar(6)='',	
  @신청년월일련번호   int =0,			
  @점포코드           varchar(10)='',	
  @보험사구분         varchar(20) = ''	

as 
    set nocount on;

    declare
        @n보험사구분 varchar(20)
        ,@n계약자    varchar(50)
        ,@n보험상품  varchar(50)

    set @n계약자   = case when @계약자   in('','00000') then '%' else '%'+@계약자+'%' end
    set @n보험상품 = case when @보험상품 in('','00000') then '%' else '%'+@보험상품+'%' end
    
    if @처리구분 = 'M'   -- master 조회
    begin
        select  a.신청년월, a.신청년월일련번호,
                a.신청년월+'-'+convert(varchar(6), 신청년월일련번호) as 문서번호,
                a.신청일자, a.계약자, a.생년월일 as 계약자생년월일, a.사업자번호,
                a.보험사코드, d.NM_CODE as 보험사명, a.보험상품, 
                a.설계사원코드, b.사원명
				, b.사업단명
				, b.본부명
				, b.지점명
				, b.센터명
				, b.팀명
                ,case when 출력여부 = 'F' then '미출력' else '출력완료' end as 출력여부,
                a.증권번호, a.계약일자,
                a.등록사원코드, (select 사원명 from 사원마스터v (nolock) where 사원코드 = a.등록사원코드) as 등록사원명
                -- a.수정사원코드, a.수정일자
        from    보험상품비교설명확인서_목록 as a (nolock)
        inner join
                사원마스터v as b (nolock)
        on      a.설계사원코드 = b.사원코드
        inner join
                F_ORG_TopDown(@점포코드) as c
        on      b.직상점포코드 = c.점포코드
        inner join
                SY_HRCODE as d (nolock)
        on      a.보험사코드 = d.CD_CODE
        and     d.CL_CODE = 'IS01'
	    where   a.신청일자 between @신청_시작일자 and @신청_종료일자 
        and     a.보험사코드    like @보험사코드+'%'
        and     a.설계사원코드  like @설계사원코드+'%'
        and     a.계약자        like @n계약자+'%'
        and     a.보험상품      like @n보험상품+'%'
        -- and     c.보험사구분 like @n보험사구분
        order by a.수정일자 desc
    end

    if @처리구분 = 'O'   -- 한건 조회
    begin
        select  a.신청년월, a.신청년월일련번호,
                a.신청년월+'-'+convert(varchar(6), 신청년월일련번호) as 문서번호,
                a.신청일자, a.계약자, a.생년월일 as 계약자생년월일, a.사업자번호,
                a.보험사코드, c.NM_CODE as 보험사명, a.보험상품, 
                a.설계사원코드, b.사원명
				, b.사업단명
				, b.본부명
				, b.지점명
				, b.센터명
				, b.팀명
				, 출력여부, a.증권번호, a.계약일자
                --, a.등록사원코드, a.수정사원코드, a.등록일자, a.수정일자
                , case when isnull(a.생년월일,'') = ''
                    then a.사업자번호
                    else left(a.생년월일,4)+'-'+substring(a.생년월일,5,2)+'-'+right(a.생년월일,2)
                end as 계약자생년월일2
        from    보험상품비교설명확인서_목록 as a (nolock)
        inner join
                사원마스터v as b (nolock)
        on      a.설계사원코드 = b.사원코드
        inner join
                SY_HRCODE as c (nolock)
        on      a.보험사코드 = c.CD_CODE
        and     c.CL_CODE = 'IS01'
        where   a.신청년월 = @신청년월
        and     a.신청년월일련번호 = @신청년월일련번호
    end

    if @처리구분 = 'P'   -- 출력용 조회
    begin
        select  a.신청년월+'-'+convert(varchar(6), 신청년월일련번호) as 문서번호,
                a.신청일자, a.계약자,
                case when isnull(a.생년월일,'') = ''
                    then a.사업자번호
                    else left(a.생년월일,4)+'-'+substring(a.생년월일,5,2)+'-'+right(a.생년월일,2)
                end as 계약자생년월일,
                c.NM_CODE as 보험사명, a.보험상품, 
                b.사원명,
                case when isnull(b.지점명,'') = '' then b.사업단명+' / '+b.본부명 else b.지점명 end as 조직,
                a.증권번호, a.계약일자
        from    보험상품비교설명확인서_목록 as a (nolock)
         inner join
                사원마스터v as b (nolock)
        on      a.설계사원코드 = b.사원코드
        inner join
                SY_HRCODE as c (nolock)
        on      a.보험사코드 = c.CD_CODE
        and     c.CL_CODE = 'IS01'
	    where   a.신청년월 = @신청년월
        and     a.신청년월일련번호 = @신청년월일련번호
    end
		 
    if @처리구분 = 'T'   -- 상품정보
    begin
        select  a.상세일련번호, a.신청년월, a.신청년월일련번호, a.보험사코드, b.NM_CODE as 보험사명, 
                a.보험상품, a.비고  , a.등록사원코드, a.등록일자
                ,ROW_NUMBER() OVER(order by getDate()) as 번호
        from    보험상품비교설명확인서_상세 as a (nolock)
        inner join
                SY_HRCODE as b (nolock)
        on      a.보험사코드 = b.CD_CODE
        and     b.CL_CODE = 'IS01'
        where   a.신청년월 = @신청년월
        and     a.신청년월일련번호 = @신청년월일련번호 
        order by 보험사명
    end

    if @처리구분 = 'PD'   -- 상품정보 - 출력용
    begin
        select  ROW_NUMBER() OVER(order by getDate()) as 번호,
                b.NM_CODE as 보험사명,
                a.보험상품,
                a.비고
        from    보험상품비교설명확인서_상세 a (nolock)
        inner join
                SY_HRCODE as b (nolock)
        on      a.보험사코드 = b.CD_CODE
        and     b.CL_CODE = 'IS01'
	    where   a.신청년월 = @신청년월
        and     a.신청년월일련번호 = @신청년월일련번호 
        order by 보험사명
    end
/*	
 -- drop table 보험상품비교설명확인서_상세
 create table 보험상품비교설명확인서_상세(
  상세일련번호         bigint not null identity(1,1),
  신청년월             varchar(6) not null,
  신청년월일련번호     int not null,        
  보험사코드           varchar(10) not null,
  보험상품            varchar(100) null,
  비고                 varchar(100) null,
   
  등록사원코드         varchar(10) null,
  등록일자             datetime default getdate(),
  수정사원코드         varchar(10) null,
  수정일자             datetime default getdate(),
  primary key( 상세일련번호 )
 )
 */


