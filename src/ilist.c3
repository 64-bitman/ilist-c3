module ilist;

excuse
{
	END_OF_LIST
}

struct IList<Type>
{
	IList* next;
	IList* prev;
}

fn void IList.init(&self) @inline
{
	self.next = self;
	self.prev = self;
}

<*
 Insert the element "ele" after "self". Note that the element does not need to
 be initialized beforehand. Do not insert "ele" if it is already part of a list

 @param [&inout] ele : "List to insert element at end"
*>
fn void IList.insert(&self, IList* ele) @inline
{
	self.prev = ele;
	self.next = ele.next;
	ele.next = self;
	self.next.prev = self;
}

<*
 Insert another list to the end of "self".

 @param [&inout] other : "Other list to insert"
*>
fn void IList.insert_list(&self, IList* other) @inline
{
	if (other.is_empty()) return;

	other.next.prev = self;
	other.prev.next = self.next;
	self.next.prev = other.prev;
	self.next = other.next;
}

<*
 Unlink the element from the list it is in. This leaves the element in an
 undefined state.

 @require self.next != null
 @require self.prev != null
*>
fn void IList.remove(&self) @inline
{
	self.next.prev = self.prev;
	self.prev.next = self.next;
	self.next = null;
	self.prev = null;
}

<*
 @return "true if list is empty"
*>
fn bool IList.is_empty(&self) @inline
{
	return self.prev == self.next;
}

<*
 @return "Length of list (note that list wraps around!)"
*>
fn sz IList.get_length(&self) @inline
{
	IList* ele = self.next;
	sz len     = 0;

	while (ele != self)
	{
		ele = ele.next;
		len++;
	}
	return len;
}

<*
 Return the container that holds the list link which is named "#field"

 @param #field : "Field that link is named"
 @return "Pointer to container"
*>
macro Type* IList.@container(&self, #field)
{
	var $off = $reflect(Type.$eval($stringify(#field))).offset;
	return (Type*)((char*)self - $off);
}

macro @find_link(c, #field) @local
{
	return &c.$eval($stringify(#field));
}

<*
 This should be called before iterating a list with "@next()"
*>
macro start(next)
{
	*next = null;
}

<*
 Return a pointer to the next element. "next" will be set to the next element
 after this call, and should be null at the start (see "start()"). This means
 it is safe to remove the current the element from the list while iterating.

 @param [&inout] next : "Pointer to element (not list link!)"
 @param [&inout] head : "Pointer to head of list (not the element!)"
 @param #field : "Name of field for list link"
 @return "Pointer to element "
 @return? END_OF_LIST
*>
macro @next(next, head, #field)
{
	if (*next != null && @find_link(*next, #field) == head)
	{
		return END_OF_LIST~;
	}

	if (*next == null) *next = head.next.@container(#field);

	IList{$Typeof(**next)}* cur      = @find_link(*next, #field);
	IList{$Typeof(**next)}* new_next = @find_link(*next, #field).next;

	*next = new_next.@container(#field);
	return cur.@container(#field);
}
