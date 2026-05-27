 /*
   사원점포변경 이력 수정
   시작년월,종료년월,변경사유만 수정가능
   작업자 : IC,Kim
   작업일 : 2016.12.20
 */
 CREATE proc [dbo].[P_SawonRegPgm_orghis_사원점포변경이력수정]
  @구분      varchar(1) = 'u',
  @사원코드  varchar(10) = '',
  @일련번호  bigint = 0,
  @시작년월  varchar(8)='',
  @종료년월  varchar(8)='',
  @변경사유  varchar(200) = '',
  @작업사원코드 varchar(10)='',
  @직책위임월  varchar(6) = ''
  as

  set nocount on;
  
  declare @ERR varchar(100),
          @조직권한명   varchar(50)

  select @조직권한명  = 조직권한명 from 사원마스터v where 사원코드 =  @작업사원코드

 if @구분 = 'u' begin

    if (@조직권한명 = '전체') begin
	
		  -- /// 조직변경이력 생성
		   update a
			  set   시작년월     = @시작년월 
				  , 종료년월     = @종료년월
				  , 변경사유     = @변경사유
				  , 변경구분     = '시작_종료일자_개별수정'
				  , 수정사원코드 = @작업사원코드
				  , 수정일자     = getdate()
				  , 직책위임월   = @직책위임월 
			 from 사원점포변경이력 a
			where a.사원코드 = @사원코드
			  and a.일련번호 = @일련번호
	 end

	 else  -- 전체권한외 수정불가..!
	  begin
           set @ERR = ' 조직변경이력은 임의수정이 불가능합니다. [조직변경]에서 조직이동 하세요.!! ' 
		   Raiserror(@ERR,16, 1, '', '', '')
		   return; 
	  end

 end

 if @구분 = 'd' 
 begin
    if (@조직권한명 = '전체') begin

	  delete a
	    from 사원점포변경이력 a
       where a.사원코드 = @사원코드
	     and a.일련번호 = @일련번호
	end
	else 
	begin  -- 전체권한외 삭제 불가..
           set @ERR = ' 조직변경이력은 임의삭제가 불가능합니다.[삭제불가] 본사에 문의해주세요.!! ' 
		   Raiserror(@ERR,16, 1, '', '', '')
		   return; 
    end
  
 end
  

