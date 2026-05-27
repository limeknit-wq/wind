
 
 -- 신전산 MegaNet 반영 완료

 -- exec P_수입수수료인사예외처리_Excel
CREATE proc [dbo].[P_수입수수료인사예외처리_Excel]
  @작업구분      char(1) = '',      --작업구분 (I:Insert)
  @마감일자      varchar(8)='',     --마감일자
  @등록자        varchar(10)='',    --등록사원  
  
  @증권번호      varchar(50)='',
  @사원코드      varchar(20)='',  
  @보험사명      varchar(50)='',   
  @사용인코드    varchar(20)=''
as
set nocount on

 -- 사원코드로 조직정보 찾기..
 DECLARE 
   @본부코드    VARCHAR(10) = '',
   @지사코드    VARCHAR(10) = '',
   @지점코드    VARCHAR(10) = '',
   @팀코드      VARCHAR(10) = '',
   @업적년월    VARCHAR(6)  = ''
   

SELECT @업적년월 = LEFT(@마감일자,6);

/***********************************************************************************************
                   증번관리_예외처리 작업 (시작)
--> 사용자가 Excel 자료를 한건씩 DB에 저장함.
*************************************************************************************************/
if @작업구분 = 'I' begin

   --1.조직 정보  (속도 문제로 인하여 제외함)
   /*
   SELECT @본부코드 = ISNULL(사업단,'')
         ,@지사코드 = ISNULL(본부,'')
		 ,@지점코드 = ISNULL(지점,'')
		 ,@팀코드   = ISNULL(팀,'')
     FROM 사원마스터V (NOLOCK)
	WHERE 사원코드 = @사원코드 
   */

    -- 입력가능일자 01일부터 ~ 12일까지
    /* 수수료팀은 입력가능하게, 2023-07-18, 정혜원과장
    M000341 나진화
    M000341 정혜원
    M000349 김지희
    M000378 김지아
    */
    if not exists(select 'X' where   right(convert(varchar(8),getdate(),112),2) between '01' and '12') -- 2025.10.22, 원복
    -- if not exists(select 'X' where   right(convert(varchar(8),getdate(),112),2) between '01' and '13') -- 2025-10-02, 허은비주임,명절연휴로 인해 마감일 13까지로 조정요청
       and not exists(select 'X' from 사원마스터v (nolock) where 사원코드 = @등록자 and 조직권한코드 = '00')
       and isnull(@등록자,'') not in('M000341','M000341','M000349','M000378')
    begin
        raiserror('입력기간이 아닙니다.',16, 1, '', '', '')
        return
    end

   --2.마감일자에 대한 데이터 삭제  (속도 문제로 인하여 제외함)
   --delete from 증번관리_예외처리 where 마감일자 = @마감일자 and 제휴사코드 = @제휴사코드 and 증권번호 = @증권번호 and 사원코드 = @사원코드 and 작업완료여부 = 'N'
   if isnull(@증권번호,'') <> ''
   begin
		--3.자료 저장(사원코드에 해당하는 조직이 없으면... 정합성여부 = 'N' 설정)
	   insert into 증번관리_예외처리(업적년월, 제휴사코드, 제휴사명, 증권번호, 사원코드, 사용인코드, 본부코드, 지사코드, 지점코드, 팀코드, 등록자, 정합성여부, 작업완료여부)
	   select @업적년월, '', @보험사명, @증권번호, UPPER(@사원코드), @사용인코드, '', '', '', '', @등록자, 'N', 'N'

	   if @@ROWCOUNT > 0 
	   begin
		  update a 
		   set 제휴사코드 = b.CD_CODE
           from 증번관리_예외처리 a
		        INNER JOIN SY_HRCODE b (NOLOCK) ON a.제휴사명 = LTRIM(RTRIM(B.NM_CODE)) AND B.CL_CODE = 'IS01' AND B.CD_CODE <> '*'
		  where a.업적년월 = @업적년월
		    and a.등록자 = @등록자	    		    
		    and a.작업완료여부 = 'N'   -- 작업 미완료건			
			AND ISNULL(A.제휴사코드,'') = '' 
	  end -- end of @@ROWCOUNT
   end
end
/***********************************************************************************************
                   증번관리_예외처리 작업 (끝)
*************************************************************************************************/

