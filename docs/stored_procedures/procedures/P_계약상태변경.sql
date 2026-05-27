
  --exec P_계약상태변 '731764', 'LA20151912542000', '20150518', '20150518', '청약철회', '수기수정', '', '130001', '청약철회'

CREATE procedure [dbo].[P_계약상태변경]
    @보험사코드		varchar(15) = '', 
	@증권번호		varchar(50) = '',	
	@시작일자		varchar(10) = '',
	@종료일자		varchar(10) = '',
	@계약상태		varchar(20) = '',	
	@변경구분		varchar(20) = '',
	@비고			varchar(200)= '',
	@등록자			varchar(15) = '',
	@계약상세상태	varchar(20) = ''
as
begin

/*
if not exists (select 'x' from 계약상태이력_GA where 계약코드 = @계약코드 and 증권번호 = @증권번호)
begin
    insert 계약상태이력 ( 계약코드, 증권번호,  시작일자,  종료일자,    계약상태, 계약상세상태, 변경구분, 비고, 등록자)
	 select  계약코드, 증권번호, 계약일자, '99991231', 계약상태, 계약상세상태,'신규등록','',@등록자 from 계약마스터_GA where 계약코드 = @계약코드
end
*/
 if isnull(@시작일자,'') = '' 
    select @시작일자 = Convert(varchar(10),GETDATE(),112)

    update a
       set a.종료일자 = convert(varchar(10),DATEADD(day,-1,@시작일자),112)
      from 계약상태이력 a
     where a.보험사코드 = @보험사코드
       and a.증권번호 = @증권번호 
       and a.일련번호 = (select MAX(b.일련번호) from 계약상태이력 b
                          where b.보험사코드 = a.보험사코드
						    and b.증권번호 = a.증권번호 
						  )

	  insert 계약상태이력 ( 
			보험사코드, 증권번호, 시작일자, 종료일자, 계약상태, 계약상세상태, 변경구분, 비고, 등록사원코드, 수정사원코드)
	  values (@보험사코드, @증권번호, @시작일자, '99991231', @계약상태, @계약상세상태,@변경구분,@비고,@등록자,@등록자)

      update 계약마스터
	     set 계약상태 = @계약상태,
		     계약상세상태 = @계약상세상태,
		     상태변경일자 = @시작일자 -- 테이블에 컬럼 없음
	   where 보험사코드 = @보험사코드
	   and	증권번호 = @증권번호 

end

