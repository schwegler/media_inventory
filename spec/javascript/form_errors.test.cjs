const { test } = require('node:test')
const assert = require('node:assert/strict')
const { readFileSync } = require('node:fs')

const source = readFileSync('app/javascript/controllers/form_errors_controller.js', 'utf8')
  .replace(/^import .*\n/gm, '').replace('export default class', 'return class')

test('a newly inserted summary focuses and describes only fields in its own form, once across reconnects', () => {
  const attributes = new Map([['aria-describedby', 'title-help']])
  const field = {
    getAttribute: name => attributes.get(name),
    setAttribute: (name, value) => attributes.set(name, value)
  }
  const form = { querySelectorAll: () => [field] }
  let focusCount = 0
  const Controller = new Function('Controller', source)(class {})
  const controller = new Controller()
  controller.element = {
    id: 'errors_new_book',
    closest: selector => selector === 'form' ? form : null,
    focus: () => { focusCount++ }
  }

  controller.connect()
  controller.connect()

  assert.equal(focusCount, 2)
  assert.equal(attributes.get('aria-invalid'), 'true')
  assert.equal(attributes.get('aria-describedby'), 'title-help errors_new_book')
})
