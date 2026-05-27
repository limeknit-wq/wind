
/*
  -- 삭제할 계약 업로드 처리
  2020.02.12
  IC,Kim
  -- exec [dbo].[P_계약_보유계약삭제관리] 'S', '', '', '', '', '', '20200201', '20200213', 'admin'
*/
CREATE proc [dbo].[P_계약_보유계약삭제관리]
@작업구분     varchar(10) ='' ,   -- D:삭제, I:등록, S:조회
@일련번호     bigint = 0,
@작업일자     varchar(8)  ='',
@보험사명     varchar(30) ='',   -- 엑셀업로드시...사용. => I
@증권번호     varchar(50) ='',
@보험사코드   varchar(10) ='',
@시작일자	  varchar(8) = '',
@종료일자	  varchar(8) = '',
@등록사원코드 varchar(10) = '',
@삭제여부     varchar(1) = ''
as
  set nocount on;

  declare @매칭_보험사코드 varchar(10),
          @MSG  varchar(100)

  if @작업구분 = 'I'  -- 엑셀 업로드..
  begin
     
--	 select @매칭_보험사코드 = a.CD_CODE
--	   from SY_HRCODE a where a.NM_CODE = @보험사명 and a.CL_CODE = 'IS01'
--	
--	if (isnull(@매칭_보험사코드,'') = '' ) -- 보험사명오류에 따른 보험사코드 오류
--	begin
--	    SET @MSG = '[' + @보험사명 +  '] 보험사명과 코드가 매칭되지 않습니다.[전산에 문의하세요!]';
--
--			RAISERROR(@MSG,16,-1)
--			RETURN;
--	end

	-- 매칭해서 올릴것.
	if exists(select 'x' from 계약마스터 where 보험사코드 = @보험사코드 and 증권번호 = @증권번호 )
	begin
	   insert into 계약_보유계약삭제관리( 
										  작업일자
										, 보험사코드
										, 증권번호
										, 계약존재여부 
										, 매칭계약_납입보험료
										, 매칭계약_수금사원코드
										, 매칭계약_모집사원코드
										, 매칭계약_계약상태
										, 매칭계약_계약자
										, 매칭계약_상품명
										, 매칭계약_계약일자
										, 매칭계약_납입회차
										, 매칭계약_최종납입월도
										, 등록사원코드 )
	   select  @작업일자, 보험사코드,  증권번호 , 'Y' 계약존재여부 
	                                    , 원보험료
										, 수금사원코드
										, 모집사원코드
										, 계약상태
										, 계약자명
										, 상품명
										, 계약일자
										, 최종납입회차
										, 최종납입월도 
	                                    , @등록사원코드
	    from 계약마스터 where 보험사코드 = @보험사코드 and 증권번호 = @증권번호 

	end
	else begin
	  insert into 계약_보유계약삭제관리(작업일자, 보험사코드, 증권번호,등록사원코드)
	  select @작업일자, @보험사코드, @증권번호 ,@등록사원코드 
	end

  end

  
  if @작업구분 = 'S'   -- 업로드 조회.
  begin
      
	 select b.NM_CODE as 보험사명, c.사원명 as 수금사원, d.사원명 as 모집사원, a.* ,'0' AS CHK
	   from  계약_보유계약삭제관리 a (nolock)
	     inner join SY_HRCODE b(nolock) on a.보험사코드 = b.CD_CODE and b.CL_CODE = 'IS01'
		 left join 사원마스터v as c(nolock) on a.매칭계약_수금사원코드 = c.사원코드
		 left join 사원마스터v as d(nolock) on a.매칭계약_모집사원코드 = d.사원코드
	 where a.작업일자 BETWEEN @시작일자 AND @종료일자 
	   and a.보험사코드 like @보험사코드+'%'
	   and a.계약삭제여부 like isnull(@삭제여부,'')+'%'


  end

  if @작업구분 = 'D'  -- 계약삭제
  begin
   
   if exists(select 'x' from 계약마스터 where 보험사코드 = @보험사코드 and 증권번호 = @증권번호 )
      begin

		  delete from 계약마스터 where 보험사코드 = @보험사코드 and 증권번호 = @증권번호 
		  delete from 계약상태이력  where 보험사코드 = @보험사코드 and 증권번호 = @증권번호 
      
          update a set 계약삭제여부 = 'Y'
		   from 계약_보유계약삭제관리 a
	      where 일련번호 = @일련번호 

      end
  end
