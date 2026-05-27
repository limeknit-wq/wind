 
    /*
	 연체율 상세 세부 내역 조회 
	 2021.10.25
	 IC,Kim

	 P_리스크_연체율_상세내역 '202109','0000000194','M430096','ISR000',9,9
	 P_리스크_연체율_상세내역 '202109','0000001496','M000118','',0
	 P_리스크_연체율_상세내역 '202109','0000000036','','ISR000',0

	 select * from 사원마스터v where 사원코드 ='M000118'
	*/
  CREATE proc [dbo].[P_리스크_연체율_상세내역]
   	   @산출년도     varchar(6) = '',
	   @점포코드     varchar(10) = '',
	   @사원코드     varchar(10) = '',
	   @보험사코드   varchar(10) = '',
	   @M회차        int = 0 
   as

    set nocount on;

	declare @M산출년도 varchar(6)

	select @M산출년도 = convert(varchar(6),dateadd(m,(@M회차 * -1), @산출년도+'01'),112) 
	 

	if isnull(@보험사코드,'') in ('ISR000','') set @보험사코드 = ''     -- 전체
	if @보험사코드 ='ISR100' set @보험사코드 ='ISR1'                    -- 생보전체
	if @보험사코드 ='ISR200' set @보험사코드 ='ISR2'                    -- 손보전체
	
	if isnull(@점포코드,'') = '' set @점포코드 ='0000000000'
	
	if (@점포코드 ='0000000000') begin
	        declare @MSG varchar(200)

			SET @MSG = '[ 회사전체 ]의 상세내역은 조회할수 없습니다.! 본사에 문의하세요!';

			RAISERROR(@MSG,16,-1)
			RETURN
	end

	set @사원코드 = isnull(@사원코드, '')  
 

	   select a.기준년월 as 산출년월, a.보험사코드, c.NM_CODE as 보험사명, a.증권번호,a.계약상태,DBO.UFN_GET_NMCODE('IS139', a.계약상태) AS 계약상태명
	          , a.사원코드, b.사원명 as 모집사원명
			  , a.계약일자, d.원보험료, d.월납P  , a.경과회차
			  , a.최종납입회차, d.납입주기, a.최종납입월도
			  , d.상품명, d.계약자명, d.보종코드 
			  , a.모집고, a.유지고 as 연체유지고
			 -- , case when a.계약상태 in ('C07','C08','C05') then ( case when a.최종납입회차 >= a.도래회차 then a.월납P else 0 end ) else a.월납P end 유지고
			  , b.사업단명, b.본부명, b.지점명, b.센터명, b.팀명, 재직구분명 
		 from 리스크_연체율상세 a(nolock)
		  inner join 사원마스터_시점별V b(nolock) on a.사원코드 = b.사원코드 and @M산출년도 between b.시작년월 and b.종료년월  
		  --inner join 사원마스터v b(nolock) on a.모집사원코드 = b.사원코드 
		   inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@M산출년도) AS ORG on b.직상점포코드 = ORG.점포코드
		   	left join 계약상태이력 b2(nolock) on a.보험사코드 = b2.보험사코드 and a.증권번호 = b2.증권번호 
	           and b2.일련번호 = ( select max(일련번호) from 계약상태이력(nolock) where 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호  and left(시작일자,6) < @M산출년도)  -- 2021.03.16 수정,,해당월전월 계약상태반영.
		  left outer join SY_HRCODE c(nolock) on a.보험사코드 = c.CD_CODE and c.CL_CODE ='IS01'
		  left outer join 계약마스터 d(nolock) on a.보험사코드 = d.보험사코드 and a.증권번호 = d.증권번호 
		 where a.기준년월       =  @M산출년도
		   and a.보험사코드 like  @보험사코드 +'%'
		   and a.유지고 > 0  -- 연체유지고..  
		   and a.사원코드  like @사원코드 +'%' -- ='M420467'
		  -- and (isnull(b.퇴직일자,'') = '' or b.퇴직일자 >= convert(varchar(6), dateadd(month,1,@산출년도+'01'),112)+'01' )
		 
   
	   -- select * from 리스크_연체율상세 where 기준년월 ='202109' and 사원코드 ='M000118'