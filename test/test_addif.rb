# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2016-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require 'test__helper'
require 'xembly/addif'

# Xembly::AddIf tests.
# Author:: Yegor Bugayenko (yegor256@gmail.com)
# Copyright:: Copyright (c) 2016-2026 Yegor Bugayenko
# License:: MIT
class TestAddIf < XeTest
  def test_skips_nodes
    dom = Nokogiri::XML('<books><book/></books>')
    Xembly::AddIf.new('book').exec(dom, [dom.xpath('/*').first])
    matches(dom.to_xml, ['/books', '/books[count(book)=1]'])
  end

  def test_selects_existing_child
    dom = Nokogiri::XML('<books><book/></books>')
    cursor = Xembly::AddIf.new('book').exec(dom, [dom.xpath('/*').first])
    assert_equal([dom.at_xpath('/books/book')], cursor, 'ADDIF did not select the existing child')
  end

  def test_selects_first_matching_child_of_each_parent
    dom = Nokogiri::XML('<root><books><book id="first"/><book id="second"/></books><books/></root>')
    cursor = Xembly::AddIf.new('book').exec(dom, dom.xpath('/root/books'))
    assert_equal(
      [dom.at_xpath('/root/books[1]/book[1]'), dom.at_xpath('/root/books[2]/book')], cursor,
      'ADDIF did not select the first matching child of each parent in cursor order'
    )
  end

  def test_preserves_and_adds_children
    dom = Nokogiri::XML('<root><books><book id="first"/><book id="second"/></books><books/></root>')
    Xembly::AddIf.new('book').exec(dom, dom.xpath('/root/books'))
    matches(dom.to_xml, ['/root/books[1][count(book)=2]', '/root/books[2][count(book)=1]'])
  end

  def test_adds_nodes
    dom = Nokogiri::XML('<books><book/></books>')
    Xembly::AddIf.new('book-2').exec(dom, [dom.xpath('/*').first])
    matches(dom.to_xml, ['/books', '/books[count(book)=1]', '/books[count(book-2)=1]'])
  end

  def test_selects_new_child
    dom = Nokogiri::XML('<books><book/></books>')
    cursor = Xembly::AddIf.new('book-2').exec(dom, [dom.xpath('/*').first])
    assert_equal([dom.at_xpath('/books/book-2')], cursor, 'ADDIF did not select the new child')
  end
end
