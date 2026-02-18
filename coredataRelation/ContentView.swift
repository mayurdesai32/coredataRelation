//
//  ContentView.swift
//  coredataRelation
//
//  Created by mayur desai on 17/02/26.
//

import SwiftUI
import CoreData
import Combine
class CoreDataManager {
    
    static let instance = CoreDataManager()
    let container: NSPersistentContainer
    let context: NSManagedObjectContext
    
    
    init() {
        container = NSPersistentContainer(name: "CoreDataContainer")
        container.loadPersistentStores{ (description, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        context = container.viewContext
    }
    
    func save(){
        do {
            try context.save()
            print("saved")
        } catch let error{
            print("Error saving core data \(error.localizedDescription)")
        }
    }
}


class CoreDataRelationshipViewModel: ObservableObject {
    let manager = CoreDataManager.instance
    
    @Published var businesses: [BusinessEntity] = []
    @Published var departments: [DepartmentEntity] = []
    @Published var employees: [EmployeeEntity] = []
    init(){
        fetchBusiness()
        fetchDepartment()
        fetchEmployee()
    }
    
    func fetchBusiness(){
        let request = NSFetchRequest<BusinessEntity>(entityName: "BusinessEntity")
        
        //for sort
        let sort = NSSortDescriptor(keyPath: \BusinessEntity.name, ascending: true)
        request.sortDescriptors = [sort]
        
        //for filter
        
//        let filter = NSPredicate(format: "id == %d", 1)
//        request.predicate = filter
  
//        let filter = NSPredicate(format: "name == %@", "apple")
//        request.predicate = filter
        
        
        do{
            businesses = try manager.context.fetch(request)
        }catch let error{
            print("Error fetching data from core data \(error.localizedDescription)")
        }
    }
    
    
  
    
    func fetchDepartment(){
        let request = NSFetchRequest<DepartmentEntity>(entityName: "DepartmentEntity")
        
        do{
            departments = try manager.context.fetch(request)
        }catch let error{
            print("Error fetching data from core data \(error.localizedDescription)")
        }
    }
    
    func fetchEmployee(){
        let request = NSFetchRequest<EmployeeEntity>(entityName: "EmployeeEntity")
        
        do{
            employees = try manager.context.fetch(request)
        }catch let error{
            print("Error fetching data from core data \(error.localizedDescription)")
        }
    }
    
    //fliter
    func fetchEmployeeBasedOnBusiness(forBusiness business: BusinessEntity){
        let request = NSFetchRequest<EmployeeEntity>(entityName: "EmployeeEntity")
        
        let filter = NSPredicate(format: "business == %@", business)
        request.predicate = filter
        
        do{
            employees = try manager.context.fetch(request)
        }catch let error{
            print("Error fetching data from core data \(error.localizedDescription)")
        }
    }
    
    
    func deleteDept(){
        let dept = departments[0]
        manager.context.delete(dept)
        save()
        
        //based on delete rule it will do ref field
    }
    
    
    
    
    
    
    func addBusiness(){
        let newBusiness = BusinessEntity(context: manager.context)
        newBusiness.name = "New Business"
        //we could add dept, employ
        save()
        //        fetchBusiness()
    }
    
    
    func addDepartment(){
        let newDepartment = DepartmentEntity(context: manager.context)
        newDepartment.name = "New marketting"
        
        newDepartment.businesses = [businesses[0]]
        
        save()
        
    }
    
    
    func addEmployee(){
        let newEmployee = EmployeeEntity(context: manager.context)
        newEmployee.name = "chris"
        newEmployee.age = 25
        newEmployee.dateJoined = Date()
        newEmployee.businesses = businesses[0]
        newEmployee.departments = departments[0]
        save()
        
    }
    
    
    
    
    func save(){
        //        manager.save()
        //        fetchBusiness()
        
        businesses.removeAll()
        departments.removeAll()
        employees.removeAll()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.manager.save()
            self.fetchBusiness()
            self.fetchDepartment()
            self.fetchEmployee()
        }
        //
        
    }
    
    
    
    
}



struct ContentView: View {
    
    @StateObject var vm = CoreDataRelationshipViewModel()
    
    
    var body: some View {
        NavigationView{
            ScrollView{
                VStack(spacing:20){
                    Button("add business"){
                        // vm.addBusiness()
//                        vm.addDepartment()
                        vm.addEmployee()
                    }
                    
                    ScrollView(.horizontal,showsIndicators: true,content: {
                        
                        HStack(alignment: .top, content: {
                            ForEach(vm.businesses, id: \.self) { business in
                                BusinessView(entity: business)
                            }
                        })
                        
                    })
                    
                    
                    
                    
                    ScrollView(.horizontal,showsIndicators: true,content: {
                        
                        HStack(alignment: .top, content: {
                            ForEach(vm.departments, id: \.self) { department in
                                DepartmentView(entity: department)
                            }
                        })
                        
                    })
                    
                    
                    ScrollView(.horizontal,showsIndicators: true,content: {
                        
                        HStack(alignment: .top, content: {
                            ForEach(vm.employees, id: \.self) { employee in
                                EmployeeView(entity: employee)
                            }
                        })
                        
                    })
                    
                    
                    
                }
            }.navigationTitle("Busnesses")
        }
    }
}

#Preview {
    ContentView()
}




struct BusinessView: View {
    
    let entity:BusinessEntity
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20, content:{
            
            Text("Name :\(entity.name ?? "no name")")
                .bold()
            
            if let departments = entity.departments?.allObjects as? [DepartmentEntity]{
                Text("Departments").bold()
                
                ForEach(departments, id: \.self) { department in
                    Text(department.name ?? "no name")
                }
                
                
                
                
            }
            
            
            if let employees = entity.employees?.allObjects as? [EmployeeEntity]{
                Text("Employees").bold()
                
                ForEach(employees, id: \.self) { employee in
                    Text(employee.name ?? "no name")
                }}
            
            
        } ).padding().frame(maxWidth: 300,alignment: .leading).background(Color(.red))
        
        
        
        
    }
}


struct DepartmentView: View {
    
    let entity:DepartmentEntity
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20, content:{
            
            Text("Name :\(entity.name ?? "no name")")
                .bold()
            
            if let businesses = entity.businesses?.allObjects as? [BusinessEntity]{
                Text("Businesses").bold()
                
                ForEach(businesses, id: \.self) { business in
                    Text(business.name ?? "no name")
                }
                
                
                
                
            }
            
            
            if let employees = entity.employees?.allObjects as? [EmployeeEntity]{
                Text("Employees").bold()
                
                ForEach(employees, id: \.self) { employee in
                    Text(employee.name ?? "no name")
                }}
            
            
        } ).padding().frame(maxWidth: 300,alignment: .leading).background(Color(.green))
        
        
        
        
    }
}


struct EmployeeView: View {
    
    let entity:EmployeeEntity
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20, content:{
            
            Text("Name :\(entity.name ?? "no name")")
                .bold()
            Text("Age :\(entity.age )")
                .bold()
            Text("Buisness :\(entity.name ?? "no name")")
                .bold()
            
            Text(entity.businesses?.name ?? "")
                .bold()
            
            Text(entity.departments?.name ?? "")
                .bold()
        } ).padding().frame(maxWidth: 300,alignment: .leading).background(Color(.blue))
        
        
        
        
    }
}
