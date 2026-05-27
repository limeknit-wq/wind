/*
  - 상품비교 확인서 이력생성 Proc
    등록, 수정, 삭제

  IC,Kim
  2017.12.27
*/
-- drop proc P_상품비교확인서_이력_등록
-- exec P_상품비교확인서_이력_등록 'u', 11, '14062029', '43243242343243', NULL, '고객명', '19810213', NULL, ISR101, '706', '755', '342', 'F', 'F', 'ADMIN'
CREATE proc [dbo].[P_상품비교확인서_이력_등록] 
  @구분             as varchar(1) = 's' 
, @일련번호         AS BIGINT = 0 
, @설계사원코드     AS VARCHAR(10) = ''
, @증권번호         AS VARCHAR(50) = ''
, @계약일자         AS VARCHAR(8)  = ''
, @고객명           AS VARCHAR(80) = ''
, @고객생년월일     AS VARCHAR(8)  = ''
, @사업자번호       AS VARCHAR(30) = ''

, @청약보험사       AS VARCHAR(10) = ''   -- gasys..SY_보험사코드.보험사코드
, @청약상품         AS VARCHAR(20) = ''   -- gasys..SY_상품비교정보.SEQ
, @유사상품1        AS VARCHAR(20) = ''   -- gasys..SY_상품비교정보.SEQ
, @유사상품2        AS VARCHAR(20) = ''   -- gasys..SY_상품비교정보.SEQ

, @생성여부         AS VARCHAR(1)  = ''  -- pdf 생성여부...기본 'F', pdf 출력생성시 'T'
, @법인여부         as varchar(1)  = '' 
, @등록사원코드     AS VARCHAR(10) = ''
as

set nocount on;

 declare @신청년월_일련번호 int,
         @신청일자 varchar(8)

 set @신청일자 = convert(varchar(8),getdate(),112);
 set @생성여부 = isnull(@생성여부,'F');
  

 if @구분 = 'i' begin
      
	  insert into 상품비교확인서_이력(
				  신청년월
				, 신청년월일련번호
				, 신청일자
				, 설계사원코드
				, 증권번호
				, 계약일자
				, 고객명
				, 고객생년월일
				, 사업자번호
				, 청약보험사
				, 청약상품
				, 유사상품1
				, 유사상품2
				, 법인여부
				, 생성여부
				, 등록사원코드
				, 수정사원코드
				)
      select  left(@신청일자,6),
	          (select isnull(max(신청년월일련번호),0)+1 from 상품비교확인서_이력 where 신청년월 = left(@신청일자,6)) as 신청년월_일련번호, 
			  @신청일자, @설계사원코드, @증권번호, @계약일자, @고객명, 
	          @고객생년월일, @사업자번호, @청약보험사, @청약상품, @유사상품1, @유사상품2, @법인여부,@생성여부,@등록사원코드,@등록사원코드

 end

 if @구분 = 'u' begin

		  update a 
			 set    
				  증권번호         = @증권번호
				, 계약일자         = @계약일자
				, 고객명           = @고객명
				, 고객생년월일     = @고객생년월일
				, 사업자번호       = @사업자번호
				, 청약보험사       = @청약보험사
				, 청약상품         = @청약상품
				, 유사상품1        = @유사상품1
				, 유사상품2        = @유사상품2
				, 생성여부         = @생성여부 
				, 법인여부         = @법인여부 
				, 수정사원코드     = @등록사원코드 
				, 수정일자         = getdate()
		   from 상품비교확인서_이력 a
		  where 일련번호 = @일련번호

 end

 if @구분 = 'd' 

     delete from 상품비교확인서_이력  where 일련번호 = @일련번호
