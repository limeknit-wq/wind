
 
CREATE proc [dbo].[P_계약마스터_배서_GA]
  @구분         char(1) = 'i',
  @SEQ          int = 0, 
  @계약코드     int = 0,
  @증권번호		varchar(50) ='', 
  @보험사코드   varchar(20) ='',
  @배서구분     varchar(50) ='',
  @배서일자     varchar(10) ='', 
   
  @수정보험료   numeric(13,0)=0,
  @차이보험료   numeric(13,0)=0,
  @이전보험료   numeric(13,0)=0,
  @수정환산     numeric(13,0)=0,
  @차이환산     numeric(13,0)=0,
  @이전환산     numeric(13,0)=0,

  @비고         varchar(100)='',
  @작업자       varchar(50)=''
as
  
  if @구분 = 'i' begin
     
    if (@SEQ <> '') and  not Exists(select 'X' from 계약마스터_배서_GA where SEQ > @SEQ) begin  -- Max(seq) 부터 수정, 삭제가능함.
	  update 계약마스터_배서_GA
		 set 수정보험료 = @수정보험료,
			 차이보험료 = @차이보험료,
			 이전보험료 = @이전보험료 ,
			 수정환산   = @수정환산,
			 차이환산   = @차이환산,
			 이전환산   = @이전환산
	   where SEQ = @SEQ	
	     and 계약코드 = @계약코드

	   update 계약마스터_GA
			 set 납입보험료 = @차이보험료,
				 환산보험료 = @차이환산
		   where 증권번호 = @증권번호
			 and 제휴사   = @보험사코드
			 and 계약코드 = @계약코드
	 end

	 if (@SEQ = '' and @@ROWCOUNT = 0) begin  -- SEQ 없는 신규이면, 처리건이 없을때...등록...
	    insert into 계약마스터_배서_GA(계약코드,증권번호,보험사코드, 배서구분,배서일자, 수정보험료,차이보험료,이전보험료,수정환산,차이환산,이전환산,비고,작업자)
	    select @계약코드,@증권번호,@보험사코드, @배서구분,@배서일자, @수정보험료,@차이보험료,@이전보험료,@수정환산,@차이환산,@이전환산,@비고,@작업자
	 
		  update 계약마스터_GA
			 set 납입보험료 = @차이보험료,
			     환산보험료 = @차이환산
		   where 증권번호 = @증권번호
			 and 제휴사 = @보험사코드
			 and 계약코드 = @계약코드
	 end    

 end

 if @구분 = 'd' begin

    if not Exists(select 'X' from 계약마스터_배서_GA where SEQ > @SEQ and 계약코드 = @계약코드) begin  -- Max(seq) 부터 수정, 삭제가능함.
	   -- 이전상태로 변경...
       update 계약마스터_GA 
	      set 납입보험료 = (select 이전보험료 from 계약마스터_배서_GA where SEQ = @SEQ )
		where 증권번호 = @증권번호
	      and 제휴사 = @보험사코드
		  and 계약코드 = @계약코드

	   delete 계약마스터_배서_GA where SEQ = @SEQ	    
    end
 end
   
