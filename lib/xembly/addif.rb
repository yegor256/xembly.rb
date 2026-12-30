# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2016-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require 'nokogiri'
require_relative '../xembly/base'

module Xembly
  # ADDIF directive
  class AddIf
    # Ctor.
    # +name+:: Node name to add
    def initialize(name)
      @name = name
    end

    def exec(dom, cursor)
      after = []
      cursor.each do |node|
        child = node.element_children.find { |e| e.name == @name }
        if child.nil?
          child = Nokogiri::XML::Node.new(@name, dom)
          node.add_child(child)
          Xembly.log.info("node \"#{@name}\" added to \"#{node.name}\"")
        end
        after.push(child)
      end
      after
    end
  end
end
