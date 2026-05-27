 
    /*
	 유지율 상세 세부 내역 조회 
	 2020.02.04
	 IC,Kim

	 P_계약_유지율_02_상세내역 'A','202109','0000000194','M430096','ISR000',9,9
	 P_계약_유지율_02_상세내역 'A','202001','','','',2,6
	 P_계약_유지율_02_상세내역 'B','202001','','','',2,6
	*/
  CREATE proc [dbo].[P_계약_유지율_02_상세내역]

	   @구분         varchar(10) = '',  -- A:유지율, B:고액유지율
	   @산출년도     varchar(6) = '',
	   @점포코드     varchar(10) = '',
	   @모집사원코드 varchar(10) = '',
	   @보험사코드   varchar(10) = '',
	   @시작회차     int = 0,
	   @종료회차     int = 0
   as

     set nocount on;
	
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

	set @모집사원코드 = isnull(@모집사원코드, '') 
	
	if @구분 = 'A'  -- 유지율 
	 begin  
	   select a.산출년월, a.보험사코드, c.NM_CODE as 보험사명, a.증권번호,a.계약상태,DBO.UFN_GET_NMCODE('IS139', a.계약상태) AS 계약상태명
	          , a.모집사원코드, b.사원명 as 모집사원명
			  , a.계약일자, a.원보험료, a.월납P, a.도래회차 as 경과회차, a.최종납입회차, a.납입주기, a.최종납입월도
			  , d.상품명, d.계약자명, d.보종코드 
			  , a.월납P as 모집고
			  , case when a.계약상태 in ('C07','C08','C05') then ( case when a.최종납입회차 >= a.도래회차 then a.월납P else 0 end ) else a.월납P end 유지고
			  , b.사업단명, b.본부명, b.지점명, b.센터명, b.팀명, 재직구분명 
		 from 계약_유지율_01_기초자료 a(nolock)
		  inner join 사원마스터_시점별V b(nolock) on a.모집사원코드 = b.사원코드 and @산출년도 between b.시작년월 and b.종료년월  
		  --inner join 사원마스터v b(nolock) on a.모집사원코드 = b.사원코드 
		   inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@산출년도) AS ORG on b.직상점포코드 = ORG.점포코드
		   	left join 계약상태이력 b2(nolock) on a.보험사코드 = b2.보험사코드 and a.증권번호 = b2.증권번호 
	           and b2.일련번호 = ( select max(일련번호) from 계약상태이력(nolock) where 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호  and left(시작일자,6) < @산출년도)  -- 2021.03.16 수정,,해당월전월 계약상태반영.
		  left outer join SY_HRCODE c(nolock) on a.보험사코드 = c.CD_CODE and c.CL_CODE ='IS01'
		  left outer join 계약마스터 d(nolock) on a.보험사코드 = d.보험사코드 and a.증권번호 = d.증권번호 
		 where a.산출년월       =  @산출년도
		   and a.보험사코드 like   @보험사코드 +'%'
		   and a.도래회차 between  @시작회차 and @종료회차
		   and a.모집사원코드 like @모집사원코드 +'%' -- ='M420467'
		   and (isnull(b.퇴직일자,'') = '' or b.퇴직일자 >= convert(varchar(6), dateadd(month,1,@산출년도+'01'),112)+'01' )
		   order by a.도래회차  
     end

	else --B:고액유지율
	 begin

	   select a.산출년월, a.보험사코드, c.NM_CODE as 보험사명, a.증권번호,a.계약상태,DBO.UFN_GET_NMCODE('IS139', a.계약상태) AS 계약상태명
	          , a.모집사원코드, b.사원명 as 모집사원명
			  , a.계약일자, a.원보험료, a.월납P, a.도래회차 as 경과회차, a.최종납입회차, a.납입주기, a.최종납입월도
			  , d.상품명, d.계약자명, d.보종코드 
			  , a.월납P as 모집고
			  , case when a.계약상태 in ('C07','C08','C05') then ( case when a.최종납입회차 >= a.도래회차 then a.월납P else 0 end ) else a.월납P end 유지고
			  , b.사업단명, b.본부명, b.지점명, b.센터명, b.팀명, 재직구분명 
		 from 계약_유지율_01_기초자료_고액계약 a(nolock)
		  inner join 사원마스터_시점별V b(nolock) on a.모집사원코드 = b.사원코드 and @산출년도 between b.시작년월 and b.종료년월   
		  inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@산출년도) AS ORG on b.직상점포코드 = ORG.점포코드
		  left outer join SY_HRCODE c(nolock) on a.보험사코드 = c.CD_CODE and c.CL_CODE ='IS01'
		  left outer join 계약마스터 d(nolock) on a.보험사코드 = d.보험사코드 and a.증권번호 = d.증권번호 
		 where a.산출년월       =  @산출년도
		   and a.보험사코드 like   @보험사코드 +'%'
		   and a.도래회차 between  @시작회차 and @종료회차
		   and a.모집사원코드 like @모집사원코드 +'%'  
		   and (isnull(b.퇴직일자,'') = '' or b.퇴직일자 >= convert(varchar(6), dateadd(month,1,@산출년도+'01'),112)+'01' )
		   order by a.도래회차  

     end