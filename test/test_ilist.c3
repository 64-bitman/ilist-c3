module test_ilist;

import std::core::test;
import ilist;

struct Container
{
	IList{Container} link;
}

fn void test_basic() @test
{
	IList{Container} list;
	Container c1;
	Container c2;
	Container c3;

	list.init();
	test::@check(list.is_empty());

	c1.link.insert(&list);
	c2.link.insert(&list);
	c3.link.insert(&list);

	test::@check(!list.is_empty());

	test::eq(list.get_length(), 3);
	// Should always get full length because list wraps around.
	test::eq(c2.link.get_length(), 3);

	Container*[] arr = { &c3, &c2, &c1 };
	sz i             = 0;

	Container* next;
	while (try ele = ilist::@next(&next, &list, link))
	{
		test::eq(arr[i++], ele);
	}
	test::eq(i, 3);

	c1.link.remove();
	i = 0;
	ilist::start(&next);
	while (try ele = ilist::@next(&next, &list, link))
	{
		test::eq(arr[i++], ele);
	}
	test::eq(i, 2);

	c2.link.remove();
	c3.link.remove();

	test::@check(list.is_empty());
	test::@error(ilist::@next(&next, &list, link), ilist::END_OF_LIST);
}
